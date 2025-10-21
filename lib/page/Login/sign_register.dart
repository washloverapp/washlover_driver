import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class sign_register extends StatefulWidget {
  const sign_register({super.key});

  @override
  State<sign_register> createState() => _sign_registerState();
}

class _sign_registerState extends State<sign_register> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _affiliateController = TextEditingController();

  final _focusName = FocusNode();
  final _focusPhone = FocusNode();
  final _focusPassword = FocusNode();
  final _focusConfirm = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _affiliateController.dispose();

    _focusName.dispose();
    _focusPhone.dispose();
    _focusPassword.dispose();
    _focusConfirm.dispose();

    super.dispose();
  }

  void _toggleObscurePassword() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _toggleObscureConfirm() {
    setState(() {
      _obscureConfirm = !_obscureConfirm;
    });
  }

  Widget _divider() =>
      Container(width: 250.0, height: 1.0, color: Colors.grey[400]);

  Widget _buildTextField({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required FocusNode focusNode,
    FocusNode? nextFocus,
    bool obscure = false,
    VoidCallback? toggleObscure,
    TextInputAction textInputAction = TextInputAction.next,

    void Function()? onSubmit,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 25.0),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscure,
        autocorrect: false,
        textInputAction: textInputAction,
        style: const TextStyle(
          fontFamily: 'WorkSansSemiBold',
          fontSize: 16.0,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          icon: Icon(icon, color: Colors.blue),
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'WorkSansSemiBold',
            fontSize: 16.0,
          ),
          suffixIcon: toggleObscure != null
              ? GestureDetector(
                  onTap: toggleObscure,
                  child: Icon(
                    obscure ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeSlash,
                    size: 15.0,
                    color: Colors.black,
                  ),
                )
              : null,
        ),
        onSubmitted: (_) {
          if (nextFocus != null) {
            FocusScope.of(context).requestFocus(nextFocus);
          } else {
            onSubmit?.call();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.only(top: 0.0),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.topCenter,
                children: [
                  Card(
                    elevation: 2.0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Container(
                      width: 300.0,
                      child: Column(
                        children: [
                          _buildTextField(
                            hint: 'ชื่อเล่น',
                            icon: FontAwesomeIcons.userLarge,
                            controller: _nameController,
                            focusNode: _focusName,
                            nextFocus: _focusPhone,
                          ),
                          _divider(),
                          _buildTextField(
                            hint: 'เบอร์โทรศัพท์',
                            icon: FontAwesomeIcons.phone,
                            controller: _phoneController,
                            focusNode: _focusPhone,
                            nextFocus: _focusPassword,
                          ),
                          _divider(),
                          _buildTextField(
                            hint: 'PINN',
                            icon: FontAwesomeIcons.key,
                            controller: _passwordController,
                            focusNode: _focusPassword,
                            nextFocus: _focusConfirm,
                            obscure: _obscurePassword,
                          ),
                          _divider(),
                          _buildTextField(
                            hint: 'Confirm PINN',
                            icon: FontAwesomeIcons.key,
                            controller: _confirmPasswordController,
                            focusNode: _focusConfirm,
                            obscure: _obscureConfirm,
                            toggleObscure: _toggleObscureConfirm,

                            textInputAction: TextInputAction.go,
                          ),
                          _divider(),
                          _buildTextField(
                            hint: 'เพื่อนแนะนำ (เบอร์โทรศัพท์)',
                            icon: FontAwesomeIcons.userGroup,
                            controller: _affiliateController,
                            focusNode: FocusNode(),
                            textInputAction: TextInputAction.done,
                          ),
                          
                        ],
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 440.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5.0),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF8E75), Color(0xFFFDC569)],
                        begin: FractionalOffset(0.2, 0.2),
                        end: FractionalOffset(1.0, 1.0),
                        stops: [0.0, 1.0],
                        tileMode: TileMode.clamp,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFFFDC569),
                          offset: Offset(1.0, 6.0),
                          blurRadius: 20.0,
                        ),
                        BoxShadow(
                          color: Color(0xFFFF8E75),
                          offset: Offset(1.0, 6.0),
                          blurRadius: 20.0,
                        ),
                      ],
                    ),
                    child: MaterialButton(
                      highlightColor: const Color.fromARGB(0, 192, 75, 75),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 42.0,
                        vertical: 10.0,
                      ),
                      onPressed: _submit,
                      child: const Text(
                        'SIGN UP',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25.0,
                          fontFamily: 'WorkSansBold',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _submit() async {}
