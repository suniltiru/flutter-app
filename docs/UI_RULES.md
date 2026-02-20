# MUA Match - UI Design Rules & Guidelines

## 🎨 **Brand Identity**

### **Primary Color**
- **MUA Pink**: `#F15E66`
- **Usage**: Primary buttons, highlights, brand elements
- **Gradient**: `#F15E66` → `#E55A5A`

### **Secondary Colors**
- **Light Theme Background**: `#FFFFFF`
- **Dark Theme Background**: `#121212`
- **Text Primary**: `#333333` (light) / `#FFFFFF` (dark)
- **Text Secondary**: `#666666` (light) / `#CCCCCC` (dark)
- **Input Background**: `#F8F8F8` (light) / `#2C2C2E` (dark)

## 🖼️ **Logo Usage**

### **Logo Files**
- **Light Theme**: `mm-logo.svg`
- **Dark Theme**: `mm-logo-dark.svg`
- **Square Version**: `mm-logo-square.svg` (for app icons)

### **Logo Sizing**
- **Splash Screen**: 70x70px
- **Login/Signup**: 60x60px
- **AppBar**: 20x20px
- **App Icon**: Multiple resolutions (auto-generated)

## 🎭 **Animation Guidelines**

### **Speed Settings**
- **Ultra Fast**: 50ms duration, 10ms delays
- **Normal**: 500ms duration, 100ms delays
- **Splash Screen**: 1500ms (normal speed only)

### **Animation Types**
- **Fade In**: `fadeIn(duration: 10.ms)`
- **Slide**: `slideY()`, `slideX()`
- **Scale**: `scale()`
- **Shake**: For error states (500ms)

## 📱 **Screen Layout Rules**

### **Padding & Spacing**
- **Horizontal Padding**: 24px
- **Vertical Spacing**: 20px between sections, 40px for major sections
- **Button Height**: 56px
- **Input Field Height**: 56px

### **Typography**
- **Primary Font**: SF Pro Display (iOS) / Roboto (Android)
- **Title Size**: 32px (mobile), 36px (tablet)
- **Body Size**: 16px (mobile), 18px (tablet)
- **Caption Size**: 14px

## 🔘 **Component Standards**

### **Buttons**
```dart
// Primary Button
ElevatedButton.styleFrom(
  backgroundColor: Color(0xFFF15E66),
  foregroundColor: Colors.white,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
  elevation: 5,
)

// Secondary Button
OutlinedButton.styleFrom(
  foregroundColor: Color(0xFFF15E66),
  side: BorderSide(color: Color(0xFFF15E66), width: 2),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
)
```

### **Input Fields**
```dart
InputDecoration(
  filled: true,
  fillColor: isDark ? Colors.grey[800] : Colors.grey[200],
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide.none,
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: Color(0xFFF15E66), width: 2),
  ),
)
```

### **Cards & Containers**
```dart
Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 20,
        offset: Offset(0, 10),
      ),
    ],
  ),
)
```

## 🌓 **Theme Implementation**

### **Automatic Theme Detection**
```dart
final themeProvider = Provider.of<ThemeProvider>(context);
final isDark = themeProvider.themeMode == ThemeMode.dark;
```

### **Theme-Specific Assets**
```dart
// Logo selection
isDark ? 'assets/images/mm-logo-dark.svg' : 'assets/images/mm-logo.svg'

// Background colors
backgroundColor: isDark ? Color(0xFF121212) : Colors.white

// Text colors
color: isDark ? Colors.white : Color(0xFF333333)
```

## 📐 **Responsive Design**

### **Breakpoints**
- **Mobile**: < 600px width
- **Tablet**: ≥ 600px width

### **Responsive Elements**
```dart
final screenSize = MediaQuery.of(context).size;
final isTablet = screenSize.width > 600;

// Font sizes
fontSize: isTablet ? 36 : 28

// Container sizes
width: isTablet ? 400 : 300
```

## 🎯 **SVG Asset Organization**

### **Folder Structure**
```
assets/
├── images/
│   ├── mm-logo.svg          # Light theme logo
│   ├── mm-logo-dark.svg     # Dark theme logo
│   ├── mm-logo-square.svg   # Square logo (app icons)
│   └── icon.png             # App icon source
└── onboarding/
    ├── boarding1.svg        # Onboarding screen 1
    ├── boarding2.svg        # Onboarding screen 2
    └── boarding3.svg        # Onboarding screen 3
```

### **SVG Implementation**
```dart
SvgPicture.asset(
  'assets/path/to/logo.svg',
  width: 60,
  height: 60,
  fit: BoxFit.contain,
  placeholderBuilder: (context) => CircularProgressIndicator(
    color: Color(0xFFF15E66),
  ),
)
```

## ⚡ **Performance Rules**

### **Animation Optimization**
- **Maximum Duration**: 500ms for normal animations
- **Ultra Fast Mode**: 50ms for user interactions
- **Splash Screen Exception**: 1500ms (normal speed only)

### **Asset Loading**
- **SVG Placeholders**: Always provide loading states
- **Error Handling**: Graceful fallbacks for missing assets
- **Caching**: Let Flutter handle automatic caching

## 🚫 **What NOT to Do**

### **Avoid These**
- ❌ Hardcoded colors (use theme variables)
- ❌ Fixed font sizes (use responsive sizing)
- ❌ Missing dark theme support
- ❌ Animations longer than 500ms (except splash)
- ❌ No placeholder for SVG loading
- ❌ Inconsistent border radius values
- ❌ Missing error states for forms

### **Required Elements**
- ✅ Theme-aware colors and assets
- ✅ Responsive design for tablet/mobile
- ✅ Loading states for all assets
- ✅ Error handling and fallbacks
- ✅ Consistent spacing and padding
- ✅ Ultra-fast animations (50ms)
- ✅ Proper SVG implementation

## 🎨 **Visual Hierarchy**

### **Element Priority**
1. **Primary Actions**: Login, Register, Get Started buttons
2. **Secondary Actions**: Forgot Password, Create Account
3. **Navigation**: Back buttons, Next buttons
4. **Information**: Descriptions, help text

### **Visual Weight**
- **Heavy**: Primary buttons, titles
- **Medium**: Input fields, secondary buttons
- **Light**: Captions, help text, pagination dots

## 📱 **Platform Consistency**

### **iOS Guidelines**
- **SF Pro Display** font family
- **Native feel** with Material Design
- **System theme** following (automatic)

### **Android Guidelines**
- **Material Design** principles
- **Roboto** font family fallback
- **System theme** following (automatic)

---

## 🚀 **Quick Reference**

### **Color Codes**
```dart
const Color(0xFFF15E66)  // MUA Pink (Primary)
const Color(0xFFE55A5A)  // MUA Pink Dark (Gradient)
const Color(0xFF121212)  // Dark Background
const Color(0xFF333333)  // Dark Text (Light Theme)
```

### **Common Sizes**
```dart
BorderRadius.circular(28)  // Buttons
BorderRadius.circular(20)  // Cards
BorderRadius.circular(12)  // Input Fields
```

### **Animation Templates**
```dart
.animate().fadeIn(delay: 10.ms, duration: 10.ms).slideY()
.animate().fadeIn(delay: 5.ms, duration: 10.ms).scale()
```

---

*This document should be followed for all UI implementations in the MUA Match app to ensure consistency and quality.*
