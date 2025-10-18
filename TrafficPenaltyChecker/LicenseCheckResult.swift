//
//  LicenseCheckResult.swift
//  TrafficPenaltyChecker
//
//  Created by Nguyen Minh Hieu on 17/10/25.
//

import Foundation

struct LicenseCheckResult {
    let licensePlate: String
    let violationStatus: String
    let hasViolation: Bool
    let violationCount: Int?
    let pendingCount: Int?
    let processedCount: Int?
    let violationDetails: ViolationDetail?
}

struct ViolationDetail {
    let plateColor: String?
    let vehicleType: String?
    let violationTime: String?
    let location: String?
    let violation: String?
    let status: String?
    let detectingUnit: String?
}

func parseLicenseCheckHTML(htmlString: String) -> LicenseCheckResult? {
    // Patterns để extract thông tin
    let violationCountPattern = #"Phát hiện <span style="color: red;">(\d+)<\/span> lỗi vi phạm"#
    let pendingCountPattern = #"(\d+) CHƯA XỬ PHẠT"#
    let processedCountPattern = #"(\d+) ĐÃ XỬ PHẠT"#
    let licensePlatePattern = #"<b style='font-weight: 550; font-size:18px;'>([^<]+)<\/b>"#
    
    // Patterns cho chi tiết vi phạm
    let plateColorPattern = #"<td class="row_left"><b[^>]*>Màu biển:<\/b><\/td>\s*<td class="row_right"><b[^>]*>([^<]+)<\/b><\/td>"#
    let vehicleTypePattern = #"<td class="row_left"><b[^>]*>Loại phương tiện:<\/b><\/td>\s*<td class="row_right"><b[^>]*>([^<]+)<\/b><\/td>"#
    let violationTimePattern = #"<td class="row_left"><b[^>]*>Thời gian vi phạm:<\/b><\/td>\s*<td class="row_right"><b[^>]*>([^<]+)<\/b><\/td>"#
    let locationPattern = #"<td class="row_left"><b[^>]*>Địa điểm vi phạm:<\/b><\/td>\s*<td class="row_right">\s*<b[^>]*>([^<]+)<\/b><\/td>"#
    let violationPattern = #"<td class="row_left"><b[^>]*>Hành vi vi phạm:<\/b><\/td>\s*<td class="row_right">\s*<b[^>]*>([^<]+)<\/b>"#
    let statusPattern = #"<td class="row_left"><b[^>]*>Trạng thái:<\/b><\/td>\s*<td class="row_right">\s*<b[^>]*><button[^>]*>([^<]+)<\/button><\/b>"#
    let detectingUnitPattern = #"<td class="row_left"><b[^>]*>Đơn vị phát hiện vi phạm:<\/b><\/td>\s*<td class="row_right">\s*<b[^>]*>([^<]+)<\/b>"#
    
    // Pattern cho trường hợp không có vi phạm
    let noViolationPattern = #"Không tìm thấy vi phạm phạt nguội"#
    let platePatternAlt = #"<b class='h1'>([^<]+)<\/b>"#
    
    // Helper function để extract text bằng regex
    func extractText(from html: String, pattern: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) else {
            return nil
        }
        
        let range = NSRange(html.startIndex..., in: html)
        guard let match = regex.firstMatch(in: html, range: range),
              let matchRange = Range(match.range(at: 1), in: html) else {
            return nil
        }
        
        return String(html[matchRange]).trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // Kiểm tra có vi phạm hay không
    let hasViolation = !htmlString.contains("Không tìm thấy vi phạm phạt nguội")
    
    // Extract thông tin cơ bản
    var licensePlate: String?
    var violationCount: Int?
    var pendingCount: Int?
    var processedCount: Int?
    
    if hasViolation {
        // Trường hợp có vi phạm
        licensePlate = extractText(from: htmlString, pattern: licensePlatePattern)
        
        if let countStr = extractText(from: htmlString, pattern: violationCountPattern) {
            violationCount = Int(countStr)
        }
        
        if let pendingStr = extractText(from: htmlString, pattern: pendingCountPattern) {
            pendingCount = Int(pendingStr)
        }
        
        if let processedStr = extractText(from: htmlString, pattern: processedCountPattern) {
            processedCount = Int(processedStr)
        }
        
        // Extract chi tiết vi phạm
        let plateColor = extractText(from: htmlString, pattern: plateColorPattern)
        let vehicleType = extractText(from: htmlString, pattern: vehicleTypePattern)
        let violationTime = extractText(from: htmlString, pattern: violationTimePattern)
        let location = extractText(from: htmlString, pattern: locationPattern)
        let violation = extractText(from: htmlString, pattern: violationPattern)
        let status = extractText(from: htmlString, pattern: statusPattern)
        let detectingUnit = extractText(from: htmlString, pattern: detectingUnitPattern)
        
        let violationDetail = ViolationDetail(
            plateColor: plateColor,
            vehicleType: vehicleType,
            violationTime: violationTime,
            location: location,
            violation: violation,
            status: status,
            detectingUnit: detectingUnit
        )
        
        let statusText = violationCount != nil ? 
            "Phát hiện \(violationCount!) lỗi vi phạm" : 
            "Có vi phạm"
        
        return LicenseCheckResult(
            licensePlate: licensePlate ?? "Không xác định",
            violationStatus: statusText,
            hasViolation: true,
            violationCount: violationCount,
            pendingCount: pendingCount,
            processedCount: processedCount,
            violationDetails: violationDetail
        )
        
    } else {
        // Trường hợp không có vi phạm
        licensePlate = extractText(from: htmlString, pattern: platePatternAlt)
        
        return LicenseCheckResult(
            licensePlate: licensePlate ?? "Không xác định",
            violationStatus: "Không vi phạm",
            hasViolation: false,
            violationCount: 0,
            pendingCount: 0,
            processedCount: 0,
            violationDetails: nil
        )
    }
}
