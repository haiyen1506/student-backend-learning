// // namespace StudentManagementAPI.Middlewares;

// // public class RequestLoggingMiddleware
// // {
// //     private readonly RequestDelegate _next;

// //     public RequestLoggingMiddleware(RequestDelegate next)
// //     {
// //         _next = next;
// //     }

// //     public async Task InvokeAsync(HttpContext context)
// //     {
// //         // Xử lý trước khi chuyển Request đi tiếp
// //         Console.WriteLine("Bat dau xu ly Request");

// //         // Chuyển Request đến thành phần tiếp theo
// //         await _next(context);

// //         // Xử lý sau khi phần tiếp theo hoàn thành
// //         Console.WriteLine("Ket thuc xu ly Request");
// //     }
// // }

// using System.Diagnostics;

// namespace StudentManagementAPI.Middlewares;

// public class RequestLoggingMiddleware
// {
//     private readonly RequestDelegate _next;
//     private readonly ILogger<RequestLoggingMiddleware> _logger;

//     public RequestLoggingMiddleware(
//         RequestDelegate next,
//         ILogger<RequestLoggingMiddleware> logger)
//     {
//         _next = next;
//         _logger = logger;
//     }

//     public async Task InvokeAsync(HttpContext context)
//     {
//         // Bắt đầu đo thời gian xử lý
//         var stopwatch = Stopwatch.StartNew();

//         // Chuyển Request đến thành phần tiếp theo
//         await _next(context);

//         // Dừng đo thời gian
//         stopwatch.Stop();

//         // Lấy thông tin Request và Response
//         var method = context.Request.Method;
//         var path = context.Request.Path;
//         var statusCode = context.Response.StatusCode;
//         var duration = stopwatch.ElapsedMilliseconds;

//         // Ghi log kết quả xử lý Request
//         _logger.LogInformation(
//             "{Method} {Path} => {StatusCode} | {Duration} ms",
//             method,
//             path,
//             statusCode,
//             duration
//         );
//     }
// }

using System.Diagnostics;

namespace StudentManagementAPI.Middlewares;

public class RequestLoggingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<RequestLoggingMiddleware> _logger;

    public RequestLoggingMiddleware(
        RequestDelegate next,
        ILogger<RequestLoggingMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        // Bắt đầu đo thời gian xử lý
        var stopwatch = Stopwatch.StartNew();

        // Chuyển Request đến thành phần tiếp theo
        await _next(context);

        // Dừng đo thời gian
        stopwatch.Stop();

        // Lấy thông tin Request và Response
        var method = context.Request.Method;
        var path = context.Request.Path;
        var statusCode = context.Response.StatusCode;
        var duration = stopwatch.ElapsedMilliseconds;

        // Ghi log kết quả xử lý Request
        _logger.LogInformation(
            "{Method} {Path} => {StatusCode} | {Duration} ms",
            method,
            path,
            statusCode,
            duration
        );
    }
}