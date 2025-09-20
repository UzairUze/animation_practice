// screens/signup_screen.dart
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AnimatedSignupScreen extends StatefulWidget {
  const AnimatedSignupScreen({super.key});

  @override
  _AnimatedSignupScreenState createState() => _AnimatedSignupScreenState();
}

class _AnimatedSignupScreenState extends State<AnimatedSignupScreen>
    with TickerProviderStateMixin {
  late AnimationController _backgroundController;
  late AnimationController _containerController;
  late AnimationController _particleController;
  late Animation<double> _containerAnimation;
  late Animation<double> _fadeAnimation;

  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _numberController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _showSuccess = false;
  bool _acceptTerms = false;

  List<FloatingShape> shapes = [];
  List<Particle> particles = [];

  @override
  void initState() {
    super.initState();

    // Background gradient animation
    _backgroundController = AnimationController(
      duration: Duration(seconds: 15),
      vsync: this,
    )..repeat();

    // Container entrance animation
    _containerController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );

    // Particle animation
    _particleController = AnimationController(
      duration: Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _containerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _containerController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _containerController,
        curve: Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    // Initialize floating shapes
    _initializeShapes();
    _initializeParticles();

    // Start entrance animation
    _containerController.forward();

    // Start particle generation
    Timer.periodic(Duration(milliseconds: 300), (timer) {
      if (mounted) {
        _addParticle();
      }
    });
  }

  void _initializeShapes() {
    shapes = [
      FloatingShape(
        left: 0.1,
        size: 80,
        color: LinearGradient(colors: [Colors.redAccent, Colors.orangeAccent]),
        shape: ShapeType.circle,
        duration: 25,
      ),
      FloatingShape(
        left: 0.2,
        size: 60,
        color: LinearGradient(colors: [Colors.blueAccent, Colors.cyanAccent]),
        shape: ShapeType.square,
        duration: 20,
      ),
      FloatingShape(
        left: 0.6,
        size: 100,
        color: LinearGradient(colors: [Colors.pinkAccent, Colors.purpleAccent]),
        shape: ShapeType.roundedSquare,
        duration: 30,
      ),
      FloatingShape(
        left: 0.8,
        size: 70,
        color: LinearGradient(colors: [Colors.indigoAccent, Colors.blueAccent]),
        shape: ShapeType.circle,
        duration: 22,
      ),
      FloatingShape(
        left: 0.4,
        size: 90,
        color: LinearGradient(colors: [Colors.deepPurpleAccent, Colors.indigo]),
        shape: ShapeType.triangle,
        duration: 28,
      ),
    ];
  }

  void _initializeParticles() {
    particles = [];
  }

  void _addParticle() {
    if (particles.length < 20) {
      setState(() {
        particles.add(
          Particle(
            left: math.Random().nextDouble(),
            size: math.Random().nextDouble() * 4 + 2,
            speed: math.Random().nextDouble() * 2 + 1,
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _containerController.dispose();
    _particleController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _numberController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated Background
          AnimatedBuilder(
            animation: _backgroundController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(
                        Color(0xFF667EEA),
                        Color(0xFFFF6B6B),
                        _backgroundController.value,
                      )!,
                      Color.lerp(
                        Color(0xFF764BA2),
                        Color(0xFFF093FB),
                        _backgroundController.value,
                      )!,
                      Color.lerp(
                        Color(0xFFF093FB),
                        Color(0xFF667EEA),
                        _backgroundController.value,
                      )!,
                      Color.lerp(
                        Color(0xFFF5576C),
                        Color(0xFF764BA2),
                        _backgroundController.value,
                      )!,
                    ],
                    stops: [0.0, 0.3, 0.7, 1.0],
                  ),
                ),
              );
            },
          ),

          // Floating Shapes
          ...shapes.map(
            (shape) => FloatingShapeWidget(
              shape: shape,
              animation: _backgroundController,
            ),
          ),

          // Floating Particles
          ...particles.map(
            (particle) => FloatingParticleWidget(
              particle: particle,
              animation: _particleController,
            ),
          ),

          // Main Content
          Center(
            child: AnimatedBuilder(
              animation: _containerAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _containerAnimation.value,
                  child: Transform.translate(
                    offset: Offset(0, 100 * (1 - _containerAnimation.value)),
                    child: Container(
                      width: 380.w,
                      margin: EdgeInsets.symmetric(horizontal: 20.w),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20.r),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                          child: Container(
                            padding: EdgeInsets.all(30.w),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                                width: 1.w,
                              ),
                            ),
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildWelcomeText(),
                                    SizedBox(height: 25.h),
                                    _buildSignupForm(),
                                    SizedBox(height: 15.h),
                                    _buildTermsAndConditions(),
                                    SizedBox(height: 25.h),
                                    _buildSignupButton(),
                                    SizedBox(height: 15.h),
                                    _buildLoginLink(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Success Message
          if (_showSuccess)
            Center(
              child: AnimatedContainer(
                duration: Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  '🎉 Account created successfully!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWelcomeText() {
    return Column(
      children: [
        Text(
          'Create Account',
          style: TextStyle(
            color: Colors.white,
            fontSize: 40.sp,
            fontWeight: FontWeight.w300,
            letterSpacing: 1,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8.h),
        Text(
          'Join us and start your journey',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 18.sp,
            fontWeight: FontWeight.w300,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSignupForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _buildAnimatedTextField(
            controller: _usernameController,
            hintText: 'Username',
            icon: Icons.person_outline,
            delay: 200,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your username';
              }
              if (value.length < 3) {
                return 'Username must be at least 3 characters';
              }
              return null;
            },
          ),
          SizedBox(height: 15.h),
          _buildAnimatedTextField(
            controller: _emailController,
            hintText: 'Email address',
            icon: Icons.email_outlined,
            delay: 300,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!RegExp(
                r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
              ).hasMatch(value)) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          SizedBox(height: 15.h),
          _buildAnimatedTextField(
            controller: _numberController,
            hintText: 'Phone number',
            icon: Icons.phone_outlined,
            delay: 400,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your phone number';
              }
              if (value.length < 10) {
                return 'Please enter a valid phone number';
              }
              return null;
            },
          ),
          SizedBox(height: 15.h),
          _buildAnimatedTextField(
            controller: _passwordController,
            hintText: 'Password',
            icon: Icons.lock_outline,
            isPassword: true,
            delay: 500,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          SizedBox(height: 15.h),
          _buildAnimatedTextField(
            controller: _confirmPasswordController,
            hintText: 'Confirm Password',
            icon: Icons.lock_outline,
            isPassword: true,
            delay: 600,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm your password';
              }
              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool isPassword = false,
    int delay = 0,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return AnimatedTextField(
      controller: controller,
      hintText: hintText,
      icon: icon,
      isPassword: isPassword,
      delay: delay,
      keyboardType: keyboardType,
      validator: validator,
    );
  }

  Widget _buildTermsAndConditions() {
    return DelayedAnimation(
      delay: Duration(milliseconds: 800),
      child: Row(
        children: [
          Checkbox(
            value: _acceptTerms,
            onChanged: (value) {
              setState(() {
                _acceptTerms = value ?? false;
              });
            },
            activeColor: Colors.white,
            checkColor: Color(0xFF667EEA),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 14.sp,
                ),
                children: [
                  TextSpan(text: 'I agree to the '),
                  TextSpan(
                    text: 'Terms and Conditions',
                    style: TextStyle(
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(text: ' and '),
                  TextSpan(
                    text: 'Privacy Policy',
                    style: TextStyle(
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignupButton() {
    return AnimatedSignupButton(
      isLoading: _isLoading,
      isEnabled: _acceptTerms,
      onPressed: _acceptTerms ? _handleSignup : null,
    );
  }

  Widget _buildLoginLink() {
    return DelayedAnimation(
      delay: Duration(milliseconds: 1000),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Already have an account? ',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 14.sp,
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text(
              'Sign In',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSignup() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(Duration(seconds: 2));

    setState(() {
      _isLoading = false;
      _showSuccess = true;
    });

    await Future.delayed(Duration(seconds: 2));

    setState(() {
      _showSuccess = false;
    });
  }
}

// Floating Shape Classes (reused from login screen)
enum ShapeType { circle, square, roundedSquare, triangle }

class FloatingShape {
  final double left;
  final double size;
  final Gradient color;
  final ShapeType shape;
  final int duration;

  FloatingShape({
    required this.left,
    required this.size,
    required this.color,
    required this.shape,
    required this.duration,
  });
}

class FloatingShapeWidget extends StatelessWidget {
  final FloatingShape shape;
  final Animation<double> animation;

  const FloatingShapeWidget({
    super.key,
    required this.shape,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Positioned(
          left: MediaQuery.of(context).size.width * shape.left,
          top:
              MediaQuery.of(context).size.height +
              (MediaQuery.of(context).size.height + 100) *
                  (animation.value - 1),
          child: Transform.rotate(
            angle: animation.value * 2 * math.pi,
            child: Container(
              width: shape.size,
              height: shape.size,
              decoration: BoxDecoration(
                gradient: shape.color,
                shape: shape.shape == ShapeType.circle
                    ? BoxShape.circle
                    : BoxShape.rectangle,
                borderRadius: shape.shape == ShapeType.roundedSquare
                    ? BorderRadius.circular(20)
                    : null,
              ),
              child: shape.shape == ShapeType.triangle
                  ? CustomPaint(painter: TrianglePainter(gradient: shape.color))
                  : null,
            ),
          ),
        );
      },
    );
  }
}

class Particle {
  final double left;
  final double size;
  final double speed;
  double position = 1.0;

  Particle({required this.left, required this.size, required this.speed});
}

class FloatingParticleWidget extends StatelessWidget {
  final Particle particle;
  final Animation<double> animation;

  const FloatingParticleWidget({
    super.key,
    required this.particle,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        double progress = (animation.value * particle.speed) % 1.0;
        return Positioned(
          left: MediaQuery.of(context).size.width * particle.left,
          top:
              MediaQuery.of(context).size.height +
              (MediaQuery.of(context).size.height + 100) * (progress - 1),
          child: Container(
            width: particle.size,
            height: particle.size,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}

class TrianglePainter extends CustomPainter {
  final Gradient gradient;

  TrianglePainter({required this.gradient});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = gradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// DelayedAnimation Widget (reused from login screen)
class DelayedAnimation extends StatefulWidget {
  final Widget child;
  final Duration delay;

  const DelayedAnimation({super.key, required this.child, required this.delay});

  @override
  _DelayedAnimationState createState() => _DelayedAnimationState();
}

class _DelayedAnimationState extends State<DelayedAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    Timer(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(opacity: _animation.value, child: widget.child);
      },
    );
  }
}

// AnimatedTextField Widget (reused from login screen)
class AnimatedTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool isPassword;
  final int delay;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const AnimatedTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.isPassword = false,
    this.delay = 0,
    this.keyboardType,
    this.validator,
  });

  @override
  _AnimatedTextFieldState createState() => _AnimatedTextFieldState();
}

class _AnimatedTextFieldState extends State<AnimatedTextField>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );

    _slideAnimation = Tween<double>(
      begin: -50.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    Timer(Duration(milliseconds: widget.delay), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_slideAnimation.value, 0),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10.r,
                    offset: Offset(0, 5.h),
                  ),
                ],
              ),
              child: TextFormField(
                controller: widget.controller,
                obscureText: widget.isPassword ? _obscureText : false,
                keyboardType: widget.keyboardType,
                validator: widget.validator,
                style: TextStyle(color: Colors.white, fontSize: 16.sp),
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 16.sp,
                  ),
                  prefixIcon: Icon(
                    widget.icon,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                  suffixIcon: widget.isPassword
                      ? IconButton(
                          icon: Icon(
                            _obscureText
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureText = !_obscureText;
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50.r),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50.r),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.5),
                      width: 2.w,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50.r),
                    borderSide: BorderSide(
                      color: Colors.red.withValues(alpha: 0.7),
                      width: 2.w,
                    ),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50.r),
                    borderSide: BorderSide(
                      color: Colors.red.withValues(alpha: 0.7),
                      width: 2.w,
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 15.h,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// AnimatedSignupButton Widget
class AnimatedSignupButton extends StatefulWidget {
  final bool isLoading;
  final bool isEnabled;
  final VoidCallback? onPressed;

  const AnimatedSignupButton({
    super.key,
    required this.isLoading,
    required this.isEnabled,
    required this.onPressed,
  });

  @override
  _AnimatedSignupButtonState createState() => _AnimatedSignupButtonState();
}

class _AnimatedSignupButtonState extends State<AnimatedSignupButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );

    _slideAnimation = Tween<double>(
      begin: 100.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    Timer(Duration(milliseconds: 700), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Container(
              width: double.infinity,
              height: 50.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50.r),
                gradient: widget.isLoading
                    ? LinearGradient(colors: [Colors.green, Colors.greenAccent])
                    : widget.isEnabled
                    ? LinearGradient(
                        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                      )
                    : LinearGradient(
                        colors: [Colors.grey, Colors.grey.shade600],
                      ),
                boxShadow: [
                  BoxShadow(
                    color: widget.isEnabled
                        ? Color(0xFF667EEA).withValues(alpha: 0.4)
                        : Colors.grey.withValues(alpha: 0.3),
                    blurRadius: 15.r,
                    offset: Offset(0, 8.h),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(50.r),
                  onTap: widget.isEnabled && !widget.isLoading
                      ? widget.onPressed
                      : null,
                  child: Container(
                    alignment: Alignment.center,
                    child: widget.isLoading
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20.w,
                                height: 20.w,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.w,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Text(
                                'Creating Account...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            'Create Account',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
