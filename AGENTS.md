## Spectrum — Color Palette Tool for Designers

### Concept

An app for designers and developers where users build and manage color palettes, extract palettes from photos, check contrast ratios for accessibility compliance, and export palettes in multiple formats (CSS hex, SwiftUI Color, Android XML, JSON).

### Why It’s a Good Portfolio Project

Spectrum is a tool-for-professionals app, which always reads as high-value in a portfolio. It demonstrates color theory implementation, custom drawing (color wheels, swatches), accessibility knowledge (WCAG), and the ability to think about developer/designer workflows.

### Core Features

- **Palette Creator** — Create a named palette; add colors via hex input, HSB sliders, or color wheel picker
- **Photo Extraction** — Pick a photo from the library; extract a dominant 5-color palette using a k-means clustering or quantization algorithm on the pixel data
- **Palette Library** — Browse all saved palettes in a visual grid; search and tag
- **Color Detail** — View a color in hex, RGB, HSB, HSL, and P3 color space values; copy any format to clipboard
- **Contrast Checker** — Pick foreground and background colors; show WCAG contrast ratio and AA/AAA pass/fail badges for normal and large text
- **Export** — Export a palette as: CSS custom properties, SwiftUI `Color` extension code, Android colors XML, JSON, or PNG swatch sheet
- **Harmony Generator** — Given a base color, generate complementary, analogous, triadic, split-complementary, and tetradic harmonies

### Technical Surface

- **Core Image / Metal / custom pixel buffer iteration** for dominant color extraction from photos
- **K-means clustering** implementation for palette extraction (a clean algorithmic challenge)
- **`UIColorPickerViewController`** (UIKit) or custom SwiftUI color wheel
- **Core Graphics / SwiftUI Canvas** for swatch rendering and PNG export
- **`UIGraphicsImageRenderer`** for swatch sheet image generation
- **WCAG contrast ratio formula** implemented in Swift (relative luminance calculation)
- **Core Data / SwiftData** for palette persistence
