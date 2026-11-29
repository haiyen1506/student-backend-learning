// // // namespace StudentManagementAPI.Middlewares;

// // // public class RequestLoggingMiddleware
// // // {
// // //     private readonly RequestDelegate _next;

// // //     public RequestLoggingMiddleware(RequestDelegate next)
// // //     {
// // //         _next = next;
// // //     }

// // //     public async Task InvokeAsync(HttpContext context)
// // //     {
// // //         // Xử lý trước khi chuyển Request đi tiếp
// // //         Console.WriteLine("Bat dau xu ly Request");

// // //         // Chuyển Request đến thành phần tiếp theo
// // //         await _next(context);

// // //         // Xử lý sau khi phần tiếp theo hoàn thành
// // //         Console.WriteLine("Ket thuc xu ly Request");
// // //     }
// // // }

// // using System.Diagnostics;

// // namespace StudentManagementAPI.Middlewares;

// // public class RequestLoggingMiddleware
// // {
// //     private readonly RequestDelegate _next;
// //     private readonly ILogger<RequestLoggingMiddleware> _logger;

// //     public RequestLoggingMiddleware(
// //         RequestDelegate next,
// //         ILogger<RequestLoggingMiddleware> logger)
// //     {
// //         _next = next;
// //         _logger = logger;
// //     }

// //     public async Task InvokeAsync(HttpContext context)
// //     {
// //         // Bắt đầu đo thời gian xử lý
// //         var stopwatch = Stopwatch.StartNew();

// //         // Chuyển Request đến thành phần tiếp theo
// //         await _next(context);

// //         // Dừng đo thời gian
// //         stopwatch.Stop();

// //         // Lấy thông tin Request và Response
// //         var method = context.Request.Method;
// //         var path = context.Request.Path;
// //         var statusCode = context.Response.StatusCode;
// //         var duration = stopwatch.ElapsedMilliseconds;

// //         // Ghi log kết quả xử lý Request
// //         _logger.LogInformation(
// //             "{Method} {Path} => {StatusCode} | {Duration} ms",
// //             method,
// //             path,
// //             statusCode,
// //             duration
// //         );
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
//         // Ghi log lỗi phía Server
//         if (statusCode >= 500)
//         {
//             _logger.LogError(
//                 "{Method} {Path} => {StatusCode} | {Duration} ms",
//                 method, path, statusCode, duration
//             );
//         }
//         // Ghi log lỗi phía Client
//         else if (statusCode >= 400)
//         {
//             _logger.LogWarning(
//                 "{Method} {Path} => {StatusCode} | {Duration} ms",
//                 method, path, statusCode, duration
//             );
//         }
//         // Ghi log hoạt động bình thường
//         else
//         {
//             _logger.LogInformation(
//                 "{Method} {Path} => {StatusCode} | {Duration} ms",
//                 method, path, statusCode, duration
//             );
//         }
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

        bool completed = false;

        try
        {
            // Chuyển Request đi tiếp
            await _next(context);

            completed = true;
        }
        finally
        {
            // Dừng đo thời gian
            stopwatch.Stop();

            var method = context.Request.Method;
            var path = context.Request.Path;
            var statusCode = context.Response.StatusCode;
            var duration = stopwatch.ElapsedMilliseconds;

            // Ghi log khi Request bị gián đoạn
            if (!completed)
            {
                _logger.LogWarning(
                    "{Method} {Path} bi gian doan | {Duration} ms",
                    method, path, duration
                );
            }
            // Ghi log lỗi phía Server
            else if (statusCode >= 500)
            {
                _logger.LogError(
                    "{Method} {Path} => {StatusCode} | {Duration} ms",
                    method, path, statusCode, duration
                );
            }
            // Ghi log lỗi phía Client
            else if (statusCode >= 400)
            {
                _logger.LogWarning(
                    "{Method} {Path} => {StatusCode} | {Duration} ms",
                    method, path, statusCode, duration
                );
            }
            // Ghi log hoạt động bình thường
            else
            {
                _logger.LogInformation(
                    "{Method} {Path} => {StatusCode} | {Duration} ms",
                    method, path, statusCode, duration
                );
            }
        }
    }
}