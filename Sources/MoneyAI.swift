import Foundation
import FoundationModels

@Generable
struct LedgerIntent {
 @Guide(description:"Loại yêu cầu. income khi nhận tiền, expense khi chi, transfer giữa tài khoản, chat nếu không phải yêu cầu ghi sổ",.anyOf(["income","expense","transfer","chat"]))
 var kind:String
 @Guide(description:"Tên khoản bằng tiếng Việt, tối đa 8 từ. Không kèm số tiền, ngày hoặc tài khoản")
 var note:String
 @Guide(description:"Danh mục sát nhất",.anyOf(["Lương","Thưởng","Kinh doanh","Đầu tư","Thu khác","Khoản phải thu","Ăn uống","Di chuyển","Nhà ở","Mua sắm","Hóa đơn","Giải trí","Sức khỏe","Giáo dục","Chi khác"]))
 var category:String
}
func answer41(_ text:String,mode:String) async throws -> String {
 if mode=="chat" {
  let session=LanguageModelSession(instructions:"""
  Bạn là trợ lý nhập liệu HD・Money trên máy Mac. Trả lời bằng tiếng Việt, tối đa 3 câu. Bạn chỉ hướng dẫn nhập thu, chi, dự thu, dự chi, chuyển tiền hoặc giải thích số liệu người dùng đưa ra. Muốn ghi sổ cần nhập nội dung, số tiền, ngày và tài khoản. Có thể nhập mỗi khoản một dòng rồi kiểm tra bản nháp và bấm Xác nhận. Không được nói đã lưu hay thay đổi dữ liệu. Không tự bịa số dư hoặc giao dịch. Không có quyền truy cập sổ.
  """)
  return try await session.respond(to:text,options:GenerationOptions(samplingMode:.greedy,maximumResponseTokens:280)).content
 }
 let session=LanguageModelSession(instructions:"""
 Phân loại một câu ghi sổ tiếng Việt. Chỉ dùng transfer khi chuyển giữa hai tài khoản của chính mình. Nhận lương hoặc được trả tiền là income. Mua đồ, ăn sáng, đi xe, trả tiền là expense. Tóm tắt ngắn gọn bằng tiếng Việt, ví dụ Ăn sáng. Ngày tháng theo thứ tự ngày/tháng/năm.
 """)
 let reply=try await session.respond(to:text,generating:LedgerIntent.self,options:GenerationOptions(samplingMode:.greedy))
 return reply.content.generatedContent.jsonString
}
