// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IUniT {
    function transferFrom(address from, address to, uint256 value) external returns (bool);
}

interface IUniNFT {
    function mint(address to) external returns (uint256);
}

contract StudentMgt {
    struct Student {
        uint256 id;
        string name;
        uint8 age;
        string className;
        address studentWallet;
        bool isActive;
    }

    struct FeePayment {
        uint256 amount;
        string purpose;
        uint256 timestamp;
        bool paid;
        uint256 receiptId;
    }

    struct Course {
        string courseCode;
        string courseTitle;
        address teacher;
    }

    struct Result {
        string courseCode;
        uint8 score;
        string grade;
        address uploadedBy;
        uint256 timestamp;
    }

    address public owner;
    uint256 public studentCount;
    IUniT public uniT;
    IUniNFT public uniNFT;

    mapping(uint256 => Student) public students;
    mapping(address => uint256) public studentIdByWallet;

    mapping(uint256 => FeePayment[]) private studentFees;
    mapping(uint256 => Course[]) private studentCourses;
    mapping(uint256 => Result[]) private studentResults;

    event StudentRegistered(uint256 indexed studentId, string name);
    event StudentDeactivated(uint256 indexed studentId);
    event FeePaid(uint256 indexed studentId, uint256 amount, string purpose);
    event CourseAdded(uint256 indexed studentId, string courseCode);
    event ResultUploaded(uint256 indexed studentId, string courseCode, uint8 score,string grade);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }

    modifier studentExists(uint256 _studentId) {
        require(
            students[_studentId].studentWallet != address(0),
            "Student does not exist"
        );
        _;
    }

    constructor(address _uniT, address _uniNFT) {
        owner = msg.sender;
        uniT = IUniT(_uniT);
        uniNFT = IUniNFT(_uniNFT);
    }

    function registerStudent(string memory _name, uint8 _age, string memory _className, address _studentWallet) external onlyOwner {
        require(_studentWallet != address(0), "Invalid wallet address");
        require(studentIdByWallet[_studentWallet] == 0, "Student already exists");
        uint256 newStudentId = studentCount + 1;
        students[newStudentId] = Student({
            id: newStudentId,
            name: _name,
            age: _age,
            className: _className,
            studentWallet: _studentWallet,
            isActive: true
        });
        studentIdByWallet[_studentWallet] = newStudentId;
        studentCount = newStudentId;
        emit StudentRegistered(newStudentId, _name);
    }

    function deactivateStudent(uint256 _studentId) external onlyOwner studentExists(_studentId) {
        students[_studentId].isActive = false;
        emit StudentDeactivated(_studentId);
    }
    
    function payFees(uint256 _studentId, uint256 _amount, string memory _purpose) external studentExists(_studentId) {
        require(msg.sender == students[_studentId].studentWallet, "Only student can pay");
        require(_amount > 0, "Amount must be greater than zero");

        bool success = uniT.transferFrom(msg.sender, owner, _amount);
        require(success, "Token payment failed");
        uint256 receiptId = uniNFT.mint(msg.sender);
        studentFees[_studentId].push(
            FeePayment({
                amount: _amount,
                purpose: _purpose,
                timestamp: block.timestamp,
                paid: true,
                receiptId: receiptId
            })
        );
        emit FeePaid(_studentId, _amount, _purpose);
    }

    function addCourseToStudent(uint256 _studentId, string memory _courseCode, string memory _courseTitle, address _teacher) external onlyOwner studentExists(_studentId) {
        require(_teacher != address(0), "Invalid teacher address");
        studentCourses[_studentId].push(
            Course({
                courseCode: _courseCode,
                courseTitle: _courseTitle,
                teacher: _teacher
            })
        );
        emit CourseAdded(_studentId, _courseCode);
    }

    function uploadResult(uint256 _studentId, string memory _courseCode, uint8 _score) external onlyOwner studentExists(_studentId) {
        require(_score <= 100, "Score cannot be above 100");
        string memory grade = calculateGrade(_score);
        studentResults[_studentId].push(
            Result({
                courseCode: _courseCode,
                score: _score,
                grade: grade,
                uploadedBy: msg.sender,
                timestamp: block.timestamp
            })
        );
        emit ResultUploaded(_studentId, _courseCode, _score, grade);
    }

    function calculateGrade(uint8 _score) public pure returns (string memory) {
        if (_score >= 70) {
            return "A";
        } else if (_score >= 60) {
            return "B";
        } else if (_score >= 50) {
            return "C";
        } else if (_score >= 45) {
            return "D";
        } else if (_score >= 40) {
            return "E";
        } else {
            return "F";
        }
    }

    function getStudent(uint256 _studentId)external view studentExists(_studentId)
        returns (uint256, string memory, uint8, string memory, address, bool){
        Student memory s = students[_studentId];
        return (s.id, s.name, s.age, s.className, s.studentWallet, s.isActive);
    }

    function getStudentFees(uint256 _studentId)external view studentExists(_studentId) returns (FeePayment[] memory){
        return studentFees[_studentId];
    }

    function getStudentCourses(uint256 _studentId)external view studentExists(_studentId) returns (Course[] memory)
    {
        return studentCourses[_studentId];
    }

    function getStudentResults(uint256 _studentId)external view studentExists(_studentId) returns (Result[] memory)
    {
        return studentResults[_studentId];
    }
}