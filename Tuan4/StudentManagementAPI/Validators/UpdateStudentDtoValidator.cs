using FluentValidation;
using StudentManagementAPI.DTOs;

namespace StudentManagementAPI.Validators;

public class UpdateStudentDtoValidator
    : AbstractValidator<UpdateStudentDto>
{
    public UpdateStudentDtoValidator()
    {
        // Kiểm tra họ tên
        RuleFor(x => x.HoTen)
            .NotEmpty()
            .WithMessage("Ho ten khong duoc de trong");

        // Kiểm tra tuổi
        RuleFor(x => x.Tuoi)
            .InclusiveBetween(1, 150)
            .WithMessage("Tuoi phai tu 1 den 150");
    }
}