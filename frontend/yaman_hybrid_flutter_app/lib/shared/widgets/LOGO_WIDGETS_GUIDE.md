# Logo Widgets Enhancement Guide

## Overview
The Yaman Hybrid application now includes enhanced professional logo widgets with multiple animation types, dark mode support, responsive scaling, and watermark capabilities.

---

## Available Widgets

### 1. **AnimatedLogo**
Advanced logo widget with multiple animation types.

**Location:** `lib/shared/widgets/animated_logo.dart`

**Features:**
- ✅ Multiple animation types: Pulse, Rotate, Bounce, Combined
- ✅ Dark mode support
- ✅ Hero animation support
- ✅ Smooth, continuous animations

**Usage Example:**
```dart
AnimatedLogo(
  maxHeight: 200,
  maxWidth: 200,
  animationType: AnimationType.pulse,
  isDarkMode: false,
)
```

**Animation Types:**
- `AnimationType.pulse` - Smooth scale animation (1.0x to 1.15x)
- `AnimationType.rotate` - Full 360° rotation (4 seconds)
- `AnimationType.bounce` - Vertical bounce effect (800ms)
- `AnimationType.combined` - Rotation + Pulse + Bounce combined

**Properties:**
| Property | Type | Default | Description |
|----------|------|---------|-------------|
| maxHeight | double | 160 | Maximum height constraint |
| maxWidth | double | 160 | Maximum width constraint |
| padding | EdgeInsets | symmetric(vertical: 16) | Padding around logo |
| animationType | AnimationType | pulse | Animation type to use |
| isDarkMode | bool | false | Apply dark mode color |

---

### 2. **AuthHeaderLogo** (Updated)
Professional authentication header logo with responsive scaling and dark mode.

**Location:** `lib/shared/widgets/auth_header_logo.dart`

**Enhanced Features:**
- ✅ Responsive sizing based on screen width
- ✅ Dark mode support
- ✅ Optional automatic scaling
- ✅ Hero animation

**Usage Examples:**

**Standard Login/Register:**
```dart
AuthHeaderLogo(
  maxHeight: 160,
  maxWidth: 160,
  responsive: true,
)
```

**Dark Mode:**
```dart
AuthHeaderLogo(
  maxHeight: 140,
  maxWidth: 140,
  isDarkMode: true,
  responsive: true,
)
```

**Fixed Size:**
```dart
AuthHeaderLogo(
  maxHeight: 200,
  maxWidth: 200,
  responsive: false,
)
```

**Responsive Breakpoints:**
- Screen < 400px → Logo size: 120px
- Screen 400-600px → Logo size: 140px
- Screen 600-900px → Logo size: 160px
- Screen > 900px → Logo size: 180px

---

### 3. **ResponsiveLogo**
Lightweight responsive logo widget using LayoutBuilder.

**Location:** `lib/shared/widgets/responsive_logo.dart`

**Features:**
- ✅ Dynamic sizing based on container width
- ✅ Dark mode support
- ✅ Custom size override option
- ✅ Customizable padding and fit

**Usage Example:**
```dart
ResponsiveLogo(
  isDarkMode: false,
  customSize: 100, // Optional override
  padding: EdgeInsets.all(16),
  fit: BoxFit.contain,
)
```

**Properties:**
| Property | Type | Default | Description |
|----------|------|---------|-------------|
| isDarkMode | bool | false | Apply dark mode color |
| customSize | double? | null | Override automatic sizing |
| padding | EdgeInsets | all(0) | Padding around logo |
| fit | BoxFit | contain | Image fit mode |

---

### 4. **LogoWatermark**
Subtle watermark positioned absolutely, perfect for dashboards and content areas.

**Location:** `lib/shared/widgets/logo_watermark.dart`

**Features:**
- ✅ Absolute positioning with alignment options
- ✅ Adjustable opacity for subtle background effect
- ✅ Dark/Light mode support
- ✅ Responsive sizing

**Usage Example:**
```dart
Stack(
  children: [
    // Your content here
    YourContentWidget(),
    
    // Logo watermark in background
    LogoWatermark(
      alignment: Alignment.bottomRight,
      size: 100,
      opacity: 0.08,
      padding: EdgeInsets.all(24),
    ),
  ],
)
```

**Properties:**
| Property | Type | Default | Description |
|----------|------|---------|-------------|
| alignment | Alignment | bottomRight | Watermark position |
| size | double | 80 | Logo size |
| opacity | double | 0.15 | Opacity (0.0 to 1.0) |
| padding | EdgeInsets | all(16) | Distance from edges |
| isDarkMode | bool | false | Color mode |

**Common Alignments:**
- `Alignment.topLeft` - Top left corner
- `Alignment.topRight` - Top right corner
- `Alignment.bottomLeft` - Bottom left corner
- `Alignment.bottomRight` - Bottom right corner
- `Alignment.center` - Center of container

---

### 5. **LogoShowcase**
Demo widget showcasing all available logo variations.

**Location:** `lib/shared/widgets/logo_showcase.dart`

**Usage:**
```dart
// Navigate to showcase
context.go('/logo-showcase');

// Or use in your app
Navigator.of(context).push(
  MaterialPageRoute(builder: (_) => const LogoShowcase()),
);
```

---

## Implementation Guide

### Splash Screen (with Animations)
```dart
class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _navigateToLogin();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: AnimatedLogo(
            maxWidth: 300,
            maxHeight: 300,
            animationType: AnimationType.pulse,
          ),
        ),
      ),
    );
  }
}
```

### Dashboard with Watermark
```dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  return Scaffold(
    appBar: AppBar(title: Text('Dashboard')),
    body: Stack(
      children: [
        // Main content
        SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // Your dashboard content
            ],
          ),
        ),
        
        // Watermark in background
        LogoWatermark(
          alignment: Alignment.bottomRight,
          size: 100,
          opacity: 0.08,
          padding: EdgeInsets.all(24),
        ),
      ],
    ),
  );
}
```

### Login/Register with Responsive Logo
```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    body: Card(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          children: [
            AuthHeaderLogo(
              responsive: true,
              isDarkMode: false,
            ),
            SizedBox(height: 24),
            // Your form fields...
          ],
        ),
      ),
    ),
  );
}
```

---

## Best Practices

### 1. **Animation Performance**
- Use `AnimationType.pulse` for splash screens (smooth, efficient)
- Use `AnimationType.rotate` for idle states (constant motion)
- Use `AnimationType.combined` sparingly (higher CPU usage)
- Dispose animation controllers properly in `dispose()` method

### 2. **Dark Mode Integration**
```dart
final isDarkMode = Theme.of(context).brightness == Brightness.dark;

AuthHeaderLogo(
  isDarkMode: isDarkMode,
)
```

### 3. **Responsive Design**
```dart
// Let the widget handle responsive sizing
AuthHeaderLogo(responsive: true)

// Or use ResponsiveLogo for custom containers
ResponsiveLogo(
  customSize: isMobile ? 100 : 150,
)
```

### 4. **Watermark Opacity**
- Dashboard/Content: `opacity: 0.08` (very subtle)
- Card backgrounds: `opacity: 0.12` (slightly visible)
- Empty states: `opacity: 0.25` (more prominent)

### 5. **Memory Management**
Always dispose of AnimationControllers:
```dart
@override
void dispose() {
  animationController.dispose();
  super.dispose();
}
```

---

## Current Implementations

### ✅ Splash Screen
- Location: `lib/features/auth/presentation/pages/splash_screen.dart`
- Uses: `AnimatedLogo` with pulse animation
- Features: Fade in + Pulse animation

### ✅ Login Page
- Location: `lib/features/auth/presentation/pages/login_page.dart`
- Uses: `AuthHeaderLogo` (responsive, dark mode ready)
- Features: Responsive sizing, language support

### ✅ Register Page
- Location: `lib/features/auth/presentation/pages/register_page.dart`
- Uses: `AuthHeaderLogo` (responsive, dark mode ready)
- Features: Responsive sizing, language support

### ✅ Dashboard
- Location: `lib/features/dashboard/presentation/pages/dashboard_page.dart`
- Uses: `LogoWatermark` 
- Features: Bottom-right watermark with 8% opacity

---

## Troubleshooting

### Issue: Watermark blocks content
**Solution:** Increase `opacity` to make it more transparent or reposition with `alignment`.

### Issue: Animation stutters
**Solution:** Use `AnimationType.pulse` instead of `combined`. Check device performance.

### Issue: Logo not responsive
**Solution:** Ensure `responsive: true` is set on `AuthHeaderLogo` or use `ResponsiveLogo`.

### Issue: Dark mode colors not applying
**Solution:** Pass `isDarkMode: true` and ensure theme brightness is set correctly.

---

## Future Enhancements

- [ ] Add SVG logo variants
- [ ] Add custom animation builder
- [ ] Add color gradient support
- [ ] Add accessibility improvements
- [ ] Add web-specific optimizations

---

## Support

For issues or questions about logo widgets, check:
1. This guide
2. Widget documentation in code
3. LogoShowcase demo widget
4. Implementation examples in splash/login/dashboard screens
