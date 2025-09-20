// screens/login_screen.dart
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:animation_practice/screens/signup_screen.dart';

class AnimatedLoginScreen extends StatefulWidget {
  const AnimatedLoginScreen({super.key});

  @override
  _AnimatedLoginScreenState createState() => _AnimatedLoginScreenState();
}

class _AnimatedLoginScreenState extends State<AnimatedLoginScreen>
    with TickerProviderStateMixin {
  late AnimationController _backgroundController;
  late AnimationController _containerController;
  late AnimationController _particleController;
  late Animation<double> _containerAnimation;
  late Animation<double> _fadeAnimation;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _showSuccess = false;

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
    _emailController.dispose();
    _passwordController.dispose();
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
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildWelcomeText(),
                                  SizedBox(height: 25.h),
                                  _buildLoginForm(),
                                  SizedBox(height: 15.h),
                                  _buildForgotPassword(),
                                  SizedBox(height: 25.h),
                                  _buildSocialLogin(),
                                ],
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
                  '✨ Welcome back! Redirecting...',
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
          'Welcome Back',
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
          'Sign in to continue your journey',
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

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _buildAnimatedTextField(
            controller: _emailController,
            hintText: 'Email address',
            icon: Icons.email_outlined,
            delay: 400,
          ),
          SizedBox(height: 20.h),
          _buildAnimatedTextField(
            controller: _passwordController,
            hintText: 'Password',
            icon: Icons.lock_outline,
            isPassword: true,
            delay: 500,
          ),
          SizedBox(height: 25.h),
          _buildLoginButton(),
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
  }) {
    return AnimatedTextField(
      controller: controller,
      hintText: hintText,
      icon: icon,
      isPassword: isPassword,
      delay: delay,
    );
  }

  Widget _buildLoginButton() {
    return AnimatedLoginButton(isLoading: _isLoading, onPressed: _handleLogin);
  }

  Widget _buildForgotPassword() {
    return DelayedAnimation(
      delay: Duration(milliseconds: 800),
      child: TextButton(
        onPressed: () => _showMessage('Password reset link sent!'),
        child: Text(
          'Forgot your password?',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 14.sp,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }

  Widget _buildSocialLogin() {
    return DelayedAnimation(
      delay: Duration(milliseconds: 1000),
      child: Column(
        children: [
          Text(
            'Or continue with',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSocialButton(
                gradient: LinearGradient(
                  colors: [Color(0xFFDB4437), Color(0xFFFF6B6B)],
                ),
                icon: 'G',
                onTap: () => _socialLogin('Google'),
              ),
              SizedBox(width: 12.w),
              _buildSocialButton(
                gradient: LinearGradient(
                  colors: [Color(0xFF3B5998), Color(0xFF4267B2)],
                ),
                icon: 'f',
                onTap: () => _socialLogin('Facebook'),
              ),
              SizedBox(width: 12.w),
              _buildSocialButton(
                gradient: LinearGradient(
                  colors: [Color(0xFF1DA1F2), Color(0xFF0D8BD9)],
                ),
                icon: '𝕏',
                onTap: () => _socialLogin('Twitter'),
              ),
            ],
          ),
          SizedBox(height: 15.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Don\'t have an account? ',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14.sp,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AnimatedSignupScreen(),
                    ),
                  );
                },
                child: Text(
                  'Sign Up',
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
        ],
      ),
    );
  }

  Widget _buildSocialButton({
    required Gradient gradient,
    required String icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 45.w,
      height: 45.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22.5.r),
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            child: Text(
              icon,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleLogin() async {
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

  void _socialLogin(String platform) {
    _showMessage('Connecting to $platform...');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue.withValues(alpha: 0.8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

// Floating Shape Classes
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

// DelayedAnimation Widget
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

// AnimatedTextField Widget
class AnimatedTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool isPassword;
  final int delay;

  const AnimatedTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.isPassword = false,
    this.delay = 0,
  });

  @override
  _AnimatedTextFieldState createState() => _AnimatedTextFieldState();
}

class _AnimatedTextFieldState extends State<AnimatedTextField>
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
                obscureText: widget.isPassword,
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

// AnimatedLoginButton Widget
class AnimatedLoginButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const AnimatedLoginButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  _AnimatedLoginButtonState createState() => _AnimatedLoginButtonState();
}

class _AnimatedLoginButtonState extends State<AnimatedLoginButton>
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

    Timer(Duration(milliseconds: 600), () {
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
                gradient: LinearGradient(
                  colors: widget.isLoading
                      ? [Colors.green, Colors.greenAccent]
                      : [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF667EEA).withValues(alpha: 0.4),
                    blurRadius: 15.r,
                    offset: Offset(0, 8.h),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(50.r),
                  onTap: widget.isLoading ? null : widget.onPressed,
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
                                'Signing in...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            'Sign In',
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
