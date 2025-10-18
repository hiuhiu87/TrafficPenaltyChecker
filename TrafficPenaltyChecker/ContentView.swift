//
//  ContentView.swift
//  TrafficPenaltyChecker
//
//  Created by Nguyen Minh Hieu on 17/10/25.
//

import SwiftUI

struct ContentView: View {

    @StateObject private var viewModel = SearchViewModel()
    @State private var selectedVehicleType = 3
    @State private var checkResult: LicenseCheckResult?
    @State private var isLoading = false
    @State private var showingAlert = false
    @State private var alertMessage = ""

    let vehicleTypes: [String: Int] = [
        "Ôtô": 1,
        "Xe Máy": 2,
        "Xe Máy Điện": 3,
    ]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "car.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue, .cyan],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Text("Kiểm Tra Vi Phạm")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)

                        Text("Tra cứu nhanh chóng và chính xác")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)

                    // Input Section
                    VStack(spacing: 20) {
                        // License Plate Input
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Biển số xe")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)

                            TextField(
                                "Ví dụ: 29AD12345",
                                text: $viewModel.searchText
                            )
                            .textFieldStyle(CustomTextFieldStyle())
                            .autocapitalization(.allCharacters)
                            .disableAutocorrection(true)
                            .onChange(of: viewModel.searchText) {
                                oldValue,
                                newValue in
                                viewModel.searchText =
                                    viewModel.formatLicensePlate(newValue)
                            }
                        }

                        // Vehicle Type Picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Loại xe")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)

                            Picker("Loại xe", selection: $selectedVehicleType) {
                                ForEach(
                                    vehicleTypes.sorted(by: { $0.key < $1.key }
                                    ),
                                    id: \.key
                                ) { key, value in
                                    Text(key).tag(value)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        // Check Button
                        Button(action: performCheck) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(
                                            CircularProgressViewStyle(
                                                tint: .white
                                            )
                                        )
                                        .scaleEffect(0.8)
                                } else {
                                    Image(systemName: "magnifyingglass")
                                        .font(
                                            .system(size: 16, weight: .semibold)
                                        )
                                }
                                Text(
                                    isLoading
                                        ? "Đang kiểm tra..."
                                        : "Kiểm tra vi phạm"
                                )
                                .font(.headline)
                                .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: isLoading
                                        ? [.gray] : [.blue, .cyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                        }
                        .disabled(
                            isLoading || viewModel.searchText.isEmpty
                                || !viewModel.isValidLicensePlate
                        )
                        .animation(.easeInOut(duration: 0.2), value: isLoading)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 24)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(
                                color: .black.opacity(0.1),
                                radius: 10,
                                x: 0,
                                y: 5
                            )
                    )
                    .padding(.horizontal, 20)

                    // Result Section
                    if let result = checkResult {
                        VStack(spacing: 16) {
                            HStack {
                                Image(
                                    systemName: result.hasViolation
                                        ? "exclamationmark.triangle.fill"
                                        : "checkmark.circle.fill"
                                )
                                .font(.title2)
                                .foregroundColor(
                                    result.hasViolation ? .red : .green
                                )

                                Text("Kết quả kiểm tra")
                                    .font(.headline)
                                    .fontWeight(.semibold)

                                Spacer()
                            }

                            VStack(spacing: 12) {
                                ResultRowView(
                                    title: "Biển số",
                                    value: result.licensePlate,
                                    icon: selectedVehicleType == 1
                                        ? "car" : "motorcycle"
                                )

                                ResultRowView(
                                    title: "Tình trạng",
                                    value: result.violationStatus,
                                    icon: result.hasViolation
                                        ? "exclamationmark.triangle"
                                        : "checkmark.circle",
                                    valueColor: result.hasViolation
                                        ? .red : .green
                                )

                                if result.hasViolation,
                                    let details = result.violationDetails
                                {
                                    Divider()
                                        .padding(.vertical, 8)

                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Chi tiết vi phạm")
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.primary)

                                        if let vehicleType = details.vehicleType
                                        {
                                            DetailRowView(
                                                label: "Loại xe",
                                                value: vehicleType
                                            )
                                        }

                                        if let violationTime = details
                                            .violationTime
                                        {
                                            DetailRowView(
                                                label: "Thời gian",
                                                value: violationTime
                                            )
                                        }

                                        if let location = details.location {
                                            DetailRowView(
                                                label: "Địa điểm",
                                                value: location
                                            )
                                        }

                                        if let violation = details.violation {
                                            DetailRowView(
                                                label: "Hành vi",
                                                value: violation
                                            )
                                        }

                                        if let status = details.status {
                                            DetailRowView(
                                                label: "Trạng thái",
                                                value: status
                                            )
                                        }
                                    }
                                    .padding(.top, 8)
                                }

                                if let violationCount = result.violationCount,
                                    violationCount > 0
                                {
                                    Divider()
                                        .padding(.vertical, 8)

                                    HStack(spacing: 16) {
                                        VStack {
                                            Text("\(violationCount)")
                                                .font(.title2)
                                                .fontWeight(.bold)
                                                .foregroundColor(.red)
                                            Text("Tổng lỗi")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }

                                        if let pending = result.pendingCount {
                                            VStack {
                                                Text("\(pending)")
                                                    .font(.title2)
                                                    .fontWeight(.bold)
                                                    .foregroundColor(.orange)
                                                Text("Chưa xử phạt")
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                        }

                                        if let processed = result.processedCount
                                        {
                                            VStack {
                                                Text("\(processed)")
                                                    .font(.title2)
                                                    .fontWeight(.bold)
                                                    .foregroundColor(.green)
                                                Text("Đã xử phạt")
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemBackground))
                                .shadow(
                                    color: .black.opacity(0.1),
                                    radius: 10,
                                    x: 0,
                                    y: 5
                                )
                        )
                        .padding(.horizontal, 20)
                        .transition(
                            .opacity.combined(with: .move(edge: .bottom))
                        )
                    }

                    Spacer(minLength: 50)
                }
            }
            .navigationBarHidden(true)
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemGroupedBackground),
                        Color(.systemBackground),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
        }
        .alert("Thông báo", isPresented: $showingAlert) {
            Button("OK") {}
        } message: {
            Text(alertMessage)
        }
    }

    private func performCheck() {
        guard !viewModel.searchText.isEmpty else {
            alertMessage = "Vui lòng nhập biển số xe"
            showingAlert = true
            return
        }

        isLoading = true

        Task {
            if let data = await fetchNews(
                licensePLate: viewModel.searchText,
                vehicleType: selectedVehicleType
            ) {
                await MainActor.run {
                    checkResult = data
                    isLoading = false
                }
            } else {
                await MainActor.run {
                    isLoading = false
                    alertMessage = "Không thể kiểm tra. Vui lòng thử lại sau."
                    showingAlert = true
                }
            }
        }
    }
}

extension ContentView {

    func fetchNews(licensePLate: String, vehicleType: Int) async
        -> LicenseCheckResult?
    {
        let urlString = "https://phatnguoixe.com/102699"
        guard let url = URL(string: urlString) else {
            print("Invalid URL")
            return nil
        }

        let postParameters: [String: Any] = [
            "BienSo": licensePLate,
            "LoaiXe": vehicleType,
        ]

        let queryItems = postParameters.map { key, value in
            URLQueryItem(name: key, value: "\(value)")
        }
        var components = URLComponents()
        components.queryItems = queryItems

        guard let formDataString = components.query else {
            print("Failed to encode form data")
            return nil
        }
        let postData = formDataString.data(using: .utf8)

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        request.setValue(
            "application/x-www-form-urlencoded",
            forHTTPHeaderField: "Content-Type"
        )

        request.httpBody = postData

        do {
            let (data, urlResponse) = try await URLSession.shared.data(
                for: request
            )

            print("----------------------------------------")
            print(
                "Response Header: \( (urlResponse as? HTTPURLResponse)?.allHeaderFields ?? [:])"
            )
            print(
                "Status Code: \( (urlResponse as? HTTPURLResponse)?.statusCode ?? 0)"
            )
            let resultString = String(data: data, encoding: .utf8)
            print(
                "Fetched data: \(resultString ?? "Error converting data to string")"
            )
            print("----------------------------------------")

            return parseLicenseCheckHTML(htmlString: resultString ?? "")
        } catch {
            print("Failed to fetch data: \(error.localizedDescription)")
            return nil
        }
    }

}

// MARK: - Custom Views
struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
    }
}

struct ResultRowView: View {
    let title: String
    let value: String
    let icon: String
    var valueColor: Color = .primary

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fontWeight(.medium)

                Text(value)
                    .font(.body)
                    .foregroundColor(valueColor)
                    .fontWeight(.semibold)
            }

            Spacer()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct DetailRowView: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
                .fontWeight(.medium)

            Text(value)
                .font(.footnote)
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
}
