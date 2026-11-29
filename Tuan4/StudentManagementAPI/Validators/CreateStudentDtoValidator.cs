using FluentValidation;
using StudentManagementAPI.DTOs;

namespace StudentManagementAPI.Validators;

public class CreateStudentDtoValidator
    : AbstractValidator<CreateStudentDto>
{
    public CreateStudentDtoValidator()
    {
        // Kiểm tra mã sinh viên
        RuleFor(x => x.MaSinhVien)
            .Cascade(CascadeMode.Stop)
            .NotEmpty()
            .WithMessage("Ma sinh vien khong duoc de trong")
            .Matches("^[a-zA-Z0-9-]+$")
            .WithMessage("Ma sinh vien khong hop le");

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