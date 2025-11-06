# 🎨 DarY Branding Assets

## App Icon Setup

To generate app icons, you need to:

1. **Create Logo Images:**
   - `dary_logo.png` - 1024x1024px main logo (with background)
   - `dary_logo_foreground.png` - 1024x1024px foreground only (transparent background)

2. **Logo Design Guidelines:**
   - **Style:** Simple house icon with "داري | DarY" text
   - **Colors:** Primary green (#1E8449) with gold accent (#F4D03F)
   - **Format:** PNG with transparency
   - **Safe area:** Keep important elements in center 70% of canvas

3. **Generate Icons:**
   ```bash
   flutter pub get
   flutter pub run flutter_launcher_icons
   ```

4. **Rebuild App:**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

## Placeholder Logo

For now, the app uses the default Flutter icon. Replace it with your custom logo following the steps above.

## Design Recommendations

- Use a simple house/home icon as the primary element
- Include Arabic and English text: "داري | DarY"
- Maintain high contrast for visibility on various backgrounds
- Test icon on both light and dark backgrounds
- Ensure legibility at small sizes (48x48px)

## Tools for Logo Creation

- **Figma** - Professional design tool (free)
- **Canva** - Easy-to-use online tool
- **Adobe Illustrator** - Professional vector graphics
- **GIMP** - Free alternative to Photoshop

## Example Logo Structure

```
🏠 House Icon (centered)
    ↓
  داري | DarY
(in Cairo font, bold)
```

---

**Note:** Once you add your logo files to this directory, the app will automatically use them after running the flutter_launcher_icons command.

