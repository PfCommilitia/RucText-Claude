# LuaTeX Migration Testing Guide

## Changes Made

The RucText template has been fully migrated to LuaTeX with native font fallback support:

### Files Modified:
1. **`.latexmkrc`**
   - Changed `$pdf_mode = 5` (XeTeX) → `$pdf_mode = 4` (LuaTeX)
   - Removed `.xdv` from clean extensions (XeTeX-specific file type)

2. **`RucTextFont.sty`** - Complete rewrite for LuaTeX
   - **XeTeX compatibility removed** - LuaTeX-only configuration
   - Uses `luatexja-fontspec` for CJK font handling
   - Implements native LuaTeX font fallback using `luaotfload.add_fallback`
   - Preserves all original fallback chains from XeTeX version

### Font Fallback Implementation:

The new implementation uses `luaotfload.add_fallback` (introduced in luaotfload v3.12) to provide comprehensive font fallback support. All original fallback chains are preserved:

**English/Latin Fonts:**
- **Main**: Cormorant Garamond → FZShuSong-Z01 → Source Han Serif SC → Symbols Nerd Font
- **Sans**: Noto Sans CJK SC → FZHei-B01 → Symbols Nerd Font
- **Mono**: Maple Mono → FZHei-B01 → Noto Sans CJK SC → Symbols Nerd Font Mono
- **Math**: STIX Two Math → Cormorant Garamond → FZShuSong-Z01 → Source Han Serif SC → Symbols Nerd Font

**CJK Fonts:**
- **Main**: FZShuSong-Z01 → Source Han Serif SC → Symbols Nerd Font
  - **Bold**: FZHei-B01 → Noto Sans CJK SC → Symbols Nerd Font
  - **Italic**: FZKai-Z03 → Symbols Nerd Font
- **Sans**: FZHei-B01 → Noto Sans CJK SC → Symbols Nerd Font
- **Mono**: FZHei-B01 → Noto Sans CJK SC → Symbols Nerd Font Mono

### Breaking Changes:
⚠️ **XeTeX is no longer supported.** This is a LuaTeX-only template. If you need XeTeX support, use an earlier version or the previous branch.

---

## How to Test

### 1. Prerequisites
Ensure you have the following installed:
- TeX Live 2020 or later (includes LuaTeX)
- latexmk build tool
- All required fonts (see README.md)

### 2. Compilation Commands

**Using latexmk (recommended):**
```bash
latexmk main.tex
```

**Using lualatex directly:**
```bash
lualatex -synctex=1 main.tex
bibtex main
lualatex -synctex=1 main.tex
lualatex -synctex=1 main.tex
```

### 3. Verification Checklist

Compare the LuaTeX-generated PDF with the previous XeTeX version:

#### Text Rendering:
- [ ] Chinese characters render correctly
- [ ] English text renders correctly
- [ ] Font fallbacks work (test with special symbols like ①②③)
- [ ] Bold CJK text uses FZHei-B01
- [ ] Italic CJK text uses FZKai-Z03

#### Document Structure:
- [ ] Title page formats correctly
- [ ] Chinese abstract appears
- [ ] English abstract appears
- [ ] Keywords display properly
- [ ] Table of contents generates correctly
- [ ] Section headings format correctly
- [ ] Page numbering works

#### Mathematics:
- [ ] Math equations render correctly
- [ ] Math symbols are clear and properly spaced
- [ ] Bold math works (`\bm` command)
- [ ] Unicode math characters display

#### Tables and Figures:
- [ ] Tables format correctly
- [ ] Figure placement works
- [ ] Captions render properly
- [ ] Multi-row and multi-column cells work

#### Advanced Features:
- [ ] Algorithms display correctly
- [ ] Colored boxes (tcolorbox) render
- [ ] Hyperlinks work
- [ ] Citations appear correctly
- [ ] Bibliography follows GB/T 7714 format
- [ ] Footnotes with circular symbols (①②③) work

#### Layout and Spacing:
- [ ] Margins match specification (1.5cm left/right, 2cm top/bottom)
- [ ] Line spacing is 1.25
- [ ] Paragraph spacing is 0.5em
- [ ] CJK punctuation follows kaiming style
- [ ] No overfull/underfull hbox warnings

### 4. Performance Testing

Compare compilation times:
```bash
time latexmk main.tex
```

Expected result: LuaTeX should be comparable or faster than XeTeX.

### 5. Cross-Platform Testing

Test on multiple platforms:
- [ ] Linux (primary development environment)
- [ ] macOS
- [ ] Windows (MiKTeX or TeX Live)

---

## Known Issues / Expected Differences

### Potential Minor Differences:
1. **Line Breaking**: LuaTeX and XeTeX may break CJK lines slightly differently
   - This is due to different line-breaking algorithms
   - Both should be correct, just potentially different

2. **Font Rendering**: Subtle differences in glyph rendering
   - Both engines use OpenType features but implementation differs
   - Quality should be equivalent

3. **Compilation Messages**: Different warning/info messages
   - LuaTeX has more verbose output
   - This is normal and expected

### What Should NOT Change:
- Document content and text
- Overall layout and structure
- Font families used
- Page count (should be identical or very close)
- Bibliography formatting

---

## Troubleshooting

### Error: "luatexja-fontspec.sty not found"
**Solution:** Install the `luatexja` package:
```bash
tlmgr install luatexja
```

### Error: Font not found
**Solution:** Update font cache:
```bash
luaotfload-tool --update --force
```

### Error: "luaotfload.add_fallback" not found
**Solution:** Update luaotfload to version 3.12 or later:
```bash
tlmgr update luaotfload
```
This feature was introduced in luaotfload v3.12. Ensure you have TeX Live 2020 or later.

### Compilation is very slow
**Solution:** Clear auxiliary files and rebuild:
```bash
latexmk -C main.tex
latexmk main.tex
```

### Chinese characters not displaying
**Solution:**
1. Verify all CJK fonts are installed (FZShuSong-Z01, FZHei-B01, FZKai-Z03)
2. Check font names match exactly (case-sensitive)
3. Run font cache update: `luaotfload-tool --update`

---

## Font Requirements

The following fonts must be installed for the template to work:

**Primary Fonts:**
- Cormorant Garamond (Latin serif)
- Noto Sans CJK SC (Sans-serif, supports both Latin and CJK)
- Maple Mono (Monospace)
- STIX Two Math (Mathematics)

**CJK Fonts:**
- FZShuSong-Z01 (方正书宋 - Chinese serif)
- FZHei-B01 (方正黑体 - Chinese sans/bold)
- FZKai-Z03 (方正楷体 - Chinese italic/calligraphic)
- Source Han Serif SC (Noto Serif CJK SC - fallback)

**Symbol Fonts:**
- Symbols Nerd Font
- Symbols Nerd Font Mono

All fonts are used in fallback chains to ensure comprehensive glyph coverage.

---

## Reporting Issues

If you find issues with the LuaTeX migration:

1. Check that you're using TeX Live 2020 or later
2. Verify all fonts are installed
3. Compare output with XeTeX version
4. Document specific differences (screenshots helpful)
5. Report with:
   - TeX distribution and version
   - Operating system
   - Specific error messages or visual differences

---

## Next Steps

Once basic compilation is verified:

1. **Visual Comparison**: Generate PDFs with both engines and compare side-by-side
2. **Performance Benchmarking**: Measure and document compilation time differences
3. **Documentation Update**: Update README.md with LuaTeX as default
4. **Advanced Features**: Test Lua scripting possibilities for future enhancements

---

**Migration Status:** ✅ Code changes complete, awaiting testing
**Last Updated:** 2025-11-07
