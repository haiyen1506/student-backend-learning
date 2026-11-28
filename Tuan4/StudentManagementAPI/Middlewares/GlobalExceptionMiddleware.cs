using StudentManagementAPI.Common;

namespace StudentManagementAPI.Middlewares;

public class GlobalExceptionMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<GlobalExceptionMiddleware> _logger;

    public GlobalExceptionMiddleware(
        RequestDelegate next,
        ILogger<GlobalExceptionMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            // Chuyển Request đến thành phần tiếp theo
            await _next(context);
        }
        catch (OperationCanceledException)
            when (context.RequestAborted.IsCancellationRequested)
        {
            // Không chuyển Request bị hủy thành lỗi 500
            throw;
        }
        catch (Exception ex)
        {
            // Không thay đổi Response nếu đã bắt đầu gửi
            if (context.Response.HasStarted)
            {
                throw;
            }

            // Ghi log thông tin Exception
            _logger.LogError(
                ex,
                "Loi he thong khi xu ly {Method} {Path}",
                context.Request.Method,
                context.Request.Path
            );

            // Xóa Response chưa được gửi
            context.Response.Clear();

            // Thiết lập mã lỗi HTTP 500
            context.Response.StatusCode =
                StatusCodes.Status500InternalServerError;

            // Tạo Response lỗi theo cấu trúc chung
            var response = new ApiResponse<object>
            {
                Success = false,
                Message = "Da xay ra loi he thong",
                Data = null,
                Errors = null
            };

            // Chuyển đối tượng thành JSON và trả về Client
            await context.Response.WriteAsJsonAsync(response);
        }
    }
}