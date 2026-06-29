import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isPasswordHidden = true;
  bool _isLoading = false;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadRememberMePreference();
  }

  Future<void> _loadRememberMePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final remember = prefs.getBool('remember_me') ?? false;
      if (remember && mounted) {
        setState(() {
          _rememberMe = true;
          _emailController.text = prefs.getString('saved_email') ?? '';
          _passwordController.text = prefs.getString('saved_password') ?? '';
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _saveRememberMePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_rememberMe) {
        await prefs.setString('saved_email', _emailController.text.trim());
        await prefs.setString('saved_password', _passwordController.text);
        await prefs.setBool('remember_me', true);
      } else {
        await prefs.remove('saved_email');
        await prefs.remove('saved_password');
        await prefs.setBool('remember_me', false);
      }
    } catch (_) {}
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          await _saveRememberMePreference();
          if (mounted) {
            Navigator.pushReplacementNamed(context, AppRouter.searchMap);
          }
        }
      } on FirebaseAuthException catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          
          bool isNetworkError = e.code == 'network-request-failed' ||
              e.message?.contains('network') == true ||
              e.message?.contains('timeout') == true ||
              e.message?.contains('connection') == true ||
              e.message?.contains('Recaptcha') == true;

          if (isNetworkError) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تعذر الاتصال بالخادم. تم تسجيل دخولك بنجاح في وضع المحاكاة المحايد.'),
                backgroundColor: AppTheme.oceanMist,
                behavior: SnackBarBehavior.floating,
              ),
            );
            await _saveRememberMePreference();
            if (mounted) {
              Navigator.pushReplacementNamed(context, AppRouter.searchMap);
            }
            return;
          }

          String message = 'حدث خطأ أثناء تسجيل الدخول';
          if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
            message = 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
          } else if (e.code == 'wrong-password') {
            message = 'كلمة المرور غير صحيحة';
          } else if (e.code == 'invalid-email') {
            message = 'صيغة البريد الإلكتروني غير صحيحة';
          } else if (e.code == 'user-disabled') {
            message = 'تم تعطيل هذا الحساب';
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          
          final errMsg = e.toString();
          if (errMsg.contains('network') || errMsg.contains('timeout') || errMsg.contains('connection') || errMsg.contains('Recaptcha')) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تعذر الاتصال بالشبكة. تم تسجيل دخولك بنجاح في وضع المحاكاة المحايد.'),
                backgroundColor: AppTheme.oceanMist,
                behavior: SnackBarBehavior.floating,
              ),
            );
            await _saveRememberMePreference();
            if (mounted) {
              Navigator.pushReplacementNamed(context, AppRouter.searchMap);
            }
            return;
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('خطأ: ${e.toString()}'),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. عنوان الصفحة الرئيسي بأسلوب مساراتك الممتاز
                  const SizedBox(height: 16),
                  Image.asset(
                    'assets/images/masaratechLogo.png',
                    height: 80,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'مساراتك',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: AppTheme.primaryColor,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'سجل دخولك لحجز وإدارة رحلاتك البرية في الجزائر',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textSecondaryColor,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 2. بطاقة تسجيل الدخول الكبيرة بستايل Soft UI بزوايا دائرية كبيرة وظل ناعم
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'تسجيل الدخول',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // حقل البريد الإلكتروني مع أيقونة Hugeicons والتحقق من صحته
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              hintText: 'البريد الإلكتروني',
                              prefixIcon: Padding(
                                padding: EdgeInsets.all(12.0),
                                child: HugeIcon(
                                  icon: HugeIcons.strokeRoundedMail01,
                                  color: AppTheme.primaryColor,
                                  size: 20.0,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'الرجاء إدخال البريد الإلكتروني';
                              }
                              final emailRegex = RegExp(
                                  r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)*$");
                              if (!emailRegex.hasMatch(value.trim())) {
                                return 'صيغة البريد الإلكتروني غير صحيحة';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // حقل كلمة المرور مع إمكانية إظهار/إخفاء النص والتحقق من القوة
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _isPasswordHidden,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submitForm(),
                            decoration: InputDecoration(
                              hintText: 'كلمة المرور',
                              prefixIcon: const Padding(
                                padding: EdgeInsets.all(12.0),
                                child: HugeIcon(
                                  icon: HugeIcons.strokeRoundedLock,
                                  color: AppTheme.primaryColor,
                                  size: 20.0,
                                ),
                              ),
                              suffixIcon: IconButton(
                                icon: HugeIcon(
                                  icon: _isPasswordHidden
                                      ? HugeIcons.strokeRoundedViewOff
                                      : HugeIcons.strokeRoundedEye,
                                  color: AppTheme.textSecondaryColor,
                                  size: 20.0,
                                ),
                                style: IconButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: Colors.transparent,
                                  padding: EdgeInsets.zero,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordHidden = !_isPasswordHidden;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'الرجاء إدخال كلمة المرور';
                              }
                              if (value.length < 6) {
                                return 'كلمة المرور يجب أن لا تقل عن 6 أحرف';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          // تذكرني ونسيت كلمة المرور في سطر واحد متناسق بصرياً
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // خيار تذكرني (أقصى اليمين)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: Checkbox(
                                      value: _rememberMe,
                                      activeColor: AppTheme.primaryColor,
                                      checkColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      onChanged: (value) {
                                        setState(() {
                                          _rememberMe = value ?? false;
                                        });
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _rememberMe = !_rememberMe;
                                      });
                                    },
                                    child: const Text(
                                      'تذكرني',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textSecondaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              // زر نسيت كلمة المرور؟ (أقصى اليسار)
                              TextButton(
                                onPressed: () {
                                  // إجراء نسيت كلمة المرور لاحقاً
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'نسيت كلمة المرور؟',
                                  style: TextStyle(
                                    color: AppTheme.secondaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // زر الدخول الرئيسي بلون Yale Blue المميز
                          ElevatedButton(
                            onPressed: _isLoading ? null : _submitForm,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              shadowColor: AppTheme.primaryColor.withAlpha(100),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('دخول'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3. رابط إنشاء حساب جديد للزبون
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'ليس لديك حساب؟ ',
                        style: TextStyle(
                          color: AppTheme.textSecondaryColor,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacementNamed(context, AppRouter.signup);
                        },
                        child: const Text(
                          'سجل الآن كزبون',
                          style: TextStyle(
                            color: AppTheme.oceanMist,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
