// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract AdminMgt {
    enum Role {
        None,
        Principal,
        Admin,
        Teacher,
        Accountant,
        NonTeachingStaff
    }

    struct Staff {
        uint256 id;
        string name;
        Role role;
        string department;
        address wallet;
        bool isActive;
    }

    struct Timetable {
        uint256 id;
        string className;
        string course;
        string day;
        string time;
        address teacher;
    }

    address public owner;
    uint256 public staffCount;
    uint256 public timetableCount;

    mapping(uint256 => Staff) public staffs;
    mapping(address => uint256) public staffIdByWallet;
    mapping(uint256 => Timetable) public timetables;

    event StaffAdded(uint256 indexed id, string name, Role role);
    event StaffRoleUpdated(uint256 indexed id, Role newRole);
    event StaffDeactivated(uint256 indexed id);
    event TimetableAdded(uint256 indexed id, string className, string course);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }

    modifier staffExists(uint256 _staffId) {
        require(staffs[_staffId].wallet != address(0), "Staff does not exist");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function addStaff(string memory _name, Role _role, string memory _department, address _wallet) external onlyOwner {
        require(_wallet != address(0), "Invalid wallet address");
        require(staffIdByWallet[_wallet] == 0, "Staff already exists");
        uint256 newStaffId = staffCount + 1;
        staffs[newStaffId] = Staff({
            id: newStaffId,
            name: _name,
            role: _role,
            department: _department,
            wallet: _wallet,
            isActive: true
        });
        staffIdByWallet[_wallet] = newStaffId;
        staffCount = newStaffId;
        emit StaffAdded(newStaffId, _name, _role);
    }

    function updateStaffRole(uint256 _staffId, Role _newRole) external onlyOwner staffExists(_staffId) {
        staffs[_staffId].role = _newRole;
        emit StaffRoleUpdated(_staffId, _newRole);
    }

    function deactivateStaff(uint256 _staffId) external onlyOwner staffExists(_staffId) {
        staffs[_staffId].isActive = false;
        emit StaffDeactivated(_staffId);
    }

    function addTimetable(string memory _className, string memory _course, string memory _day, string memory _time, address _teacher) external onlyOwner {
        require(_teacher != address(0), "Invalid teacher address");
        uint256 newTimetableId = timetableCount + 1;
        timetables[newTimetableId] = Timetable({
            id: newTimetableId,
            className: _className,
            course: _course,
            day: _day,
            time: _time,
            teacher: _teacher
        });
        timetableCount = newTimetableId;
        emit TimetableAdded(newTimetableId, _className, _course);
    }

    function getStaff(uint256 _staffId)external view staffExists(_staffId)
        returns (uint256, string memory, Role, string memory, address, bool){
        Staff memory s = staffs[_staffId];
        return (s.id, s.name, s.role, s.department, s.wallet, s.isActive);
    }

    function getTimetable(uint256 _timetableId)external view
        returns (uint256, string memory, string memory, string memory, string memory, address){
        Timetable memory t = timetables[_timetableId];
        require(t.teacher != address(0), "Timetable does not exist");
        return (t.id, t.className, t.course, t.day, t.time, t.teacher);
    }

    function isTeacher(address _wallet) external view returns (bool) {
        uint256 staffId = staffIdByWallet[_wallet];
        return staffId != 0 && staffs[staffId].isActive && staffs[staffId].role == Role.Teacher;
    }

    function isAdmin(address _wallet) external view returns (bool) {
        if (_wallet == owner) {
            return true;
        }
        uint256 staffId = staffIdByWallet[_wallet];
        return staffId != 0 && staffs[staffId].isActive && (staffs[staffId].role == Role.Admin || staffs[staffId].role == Role.Principal);
    }
}