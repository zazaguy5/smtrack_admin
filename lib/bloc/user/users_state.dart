part of 'users_bloc.dart';

class UsersState extends Equatable {
  final String display;
  final String pic;
  final String role;
  final String id;
  final String username;
  final bool error;
  final bool isLoading;
  final List<HospitalData> hospital;
  final String hospitalSelected;
  final String departmentSelected;

  const UsersState({
    this.display = "",
    this.pic = DEFAULT_PIC,
    this.role = "GUEST",
    this.id = "",
    this.username = "",
    this.error = false,
    this.isLoading = true,
    this.hospital = const [],
    this.hospitalSelected = "",
    this.departmentSelected = ""
  });

  UsersState copyWith({
    String? display,
    String? pic,
    String? role,
    String? id,
    String? username,
    bool? error,
    bool? isLoading,
    List<HospitalData>? hospital,
    String? ward,
    String? hospitalId,
    String? type,
    String? hospitalSelected,
    String? departmentSelected
  }) {
    return UsersState(
      display: display ?? this.display,
      pic: pic ?? this.pic,
      role: role ?? this.role,
      id: id ?? this.id,
      username: username ?? this.username,
      error: error ?? this.error,
      isLoading: isLoading ?? this.isLoading,
      hospital: hospital ?? this.hospital,
      hospitalSelected: hospitalSelected ?? this.hospitalSelected,
      departmentSelected: departmentSelected ?? this.departmentSelected
    );
  }

  @override
  List<Object> get props => [display, pic, role, id, username, error, hospital, hospitalSelected, departmentSelected, isLoading];
}
