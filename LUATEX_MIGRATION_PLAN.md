# LuaTeX Migration Plan for RucText

**Date:** 2025-11-07
**Current Engine:** XeTeX
**Target Engine:** LuaTeX
**Template:** RucText (Renmin University of China LaTeX Template)

---

## Executive Summary

This document outlines the plan to migrate the RucText LaTeX template from XeTeX to LuaTeX. The migration aims to leverage LuaTeX's superior performance, extensibility via Lua scripting, and improved compatibility with modern LaTeX packages while maintaining full compatibility with existing documents.

---

## 1. Rationale for Migration

### Benefits of LuaTeX:
- **Better Performance:** LuaTeX generally offers faster compilation, especially for large documents with complex font operations
- **Enhanced Extensibility:** Native Lua scripting enables advanced document processing and automation
- **Active Development:** LuaTeX is actively maintained and represents the future of TeX development
- **Superior Font Handling:** More flexible OpenType font feature support
- **Better Memory Management:** Improved handling of large documents and complex graphics
- **Unicode Support:** Native Unicode support comparable to XeTeX
- **Package Ecosystem:** Growing ecosystem with LuaTeX-specific packages (e.g., `luaotfload`, `luatexja`)

### Project-Specific Benefits:
- Potential for Lua-based custom commands to enhance RucTextStyle functionality
- Better handling of complex CJK text with `luatexja` package
- Future-proofing the template for long-term maintenance

---

## 2. Current State Analysis

### TeX Engine Configuration
- **Engine:** XeTeX (configured via `$pdf_mode = 5` in `.latexmkrc`)
- **Build System:** latexmk with automatic BibTeX integration
- **Synctex:** Enabled for editor integration

### Document Structure
- **Document Class:** `ctexart` with `punct=kaiming` option
- **Purpose:** Chinese academic papers (coursework, not thesis)
- **Language:** Primary Chinese with English support

### Critical Packages in Use
| Package | Purpose | LuaTeX Compatibility |
|---------|---------|---------------------|
| `fontspec` | Modern font handling | ✅ Full support |
| `xeCJK` | CJK text support | ⚠️ Use `luatexja` instead |
| `unicode-math` | Unicode mathematics | ✅ Full support |
| `ctex` suite | Chinese typesetting | ✅ Full support with auto-detection |
| `hyperref` | Hyperlinks | ✅ Full support |
| `gbt7714` | Chinese bibliography | ✅ Full support |
| `geometry` | Page layout | ✅ Full support |
| Various math/table packages | Formatting | ✅ Full support |

### Font Configuration
The template uses 10 fonts with sophisticated fallback chains:
- **English:** EB Garamond (serif), Sarasa Gothic SC (sans), Maple Mono (mono)
- **Chinese:** FZShuSong-Z01 (serif), FZHei-B01 (sans/mono), FZKai-Z03 (italic)
- **Math:** STIX Two Math
- **Fallbacks:** Source Han Serif SC, Symbols Nerd Font

**Critical Dependency:** All fonts must be installed and accessible to LuaTeX.

---

## 3. Migration Strategy

### Phase 1: Preparation (Assessment & Backup)
**Duration:** 1 day

1. **Backup Current Setup**
   - Tag current working version: `git tag xetex-stable-v2025-10-22`
   - Create migration branch: `claude/luatex-migration-*`

2. **Verify Font Availability**
   - Confirm all fonts are accessible to LuaTeX via `luaotfload-tool --update`
   - Test font loading with minimal LuaTeX document

3. **Review Package Documentation**
   - Study `luatexja` documentation for CJK handling
   - Review `ctex` LuaTeX-specific options
   - Check `fontspec` differences between XeTeX and LuaTeX

### Phase 2: Core Configuration Changes
**Duration:** 2-3 hours

1. **Update Build Configuration (`.latexmkrc`)**
   ```perl
   # Change from:
   $pdf_mode = 5;  # XeTeX

   # To:
   $pdf_mode = 4;  # LuaTeX
   ```

   Additional considerations:
   - Clean file extensions remain the same
   - Add `.xdv` cleanup is XeTeX-specific (may remove for LuaTeX)
   - Verify synctex works with LuaTeX

2. **Update Font Configuration (`RucTextFont.sty`)**

   **Current approach:**
   - Uses `xeCJK` package
   - Uses `\setCJKmainfont`, `\setCJKsansfont`, `\setCJKmonofont`

   **LuaTeX approach (Option A - Recommended):**
   - Keep `fontspec` for Latin fonts (no changes needed)
   - Replace `xeCJK` with `luatexja-fontspec`
   - Use `\setmainjfont`, `\setsansjfont`, `\setmonojfont` for CJK fonts

   **LuaTeX approach (Option B - Simpler):**
   - Rely on `ctex` package's auto-detection (it supports LuaTeX natively)
   - Let `ctex` handle CJK font loading automatically
   - Only configure Latin fonts explicitly

   **Recommendation:** Start with Option B for simplicity, fall back to Option A if fine-tuning needed.

3. **Update Document Class Options (if needed)**
   - Test `ctexart` with LuaTeX (should work automatically)
   - Verify `punct=kaiming` option behavior

### Phase 3: Package Compatibility Testing
**Duration:** 4-6 hours

1. **Test Each Major Package Individually**
   - Create minimal test documents for each critical package
   - Verify output matches XeTeX version
   - Document any differences

2. **Test Package Interactions**
   - Verify `fontspec` + `unicode-math` work together
   - Test `ctex` + `luatexja` interactions
   - Verify `hyperref` compatibility with all other packages

3. **Test Custom Commands**
   - `\makedoc`, `\keywords`, `\enkeywords`, `\signature`, `\simpletitle`
   - Title page generation
   - Abstract formatting
   - Bibliography integration

### Phase 4: Full Document Testing
**Duration:** 2-3 hours

1. **Compile main.tex**
   - Full compilation with all features
   - Compare PDF output with XeTeX version
   - Check for visual differences:
     - Font rendering quality
     - Line breaking in CJK text
     - Math symbol placement
     - Table and figure layouts
     - Spacing and margins

2. **Performance Benchmarking**
   - Measure compilation time (XeTeX vs LuaTeX)
   - Compare memory usage
   - Test with larger documents if possible

3. **Cross-Platform Testing**
   - Test on Linux (current environment)
   - Test on Windows (if accessible)
   - Test on macOS (if accessible)

### Phase 5: Documentation & Finalization
**Duration:** 2-3 hours

1. **Update Documentation**
   - Update README.md with LuaTeX instructions
   - Document any font installation differences
   - Update build commands if needed
   - Note any behavioral differences from XeTeX

2. **Update Dependencies List**
   - Remove XeTeX-specific packages from documentation
   - Add LuaTeX-specific packages
   - Update font installation instructions

3. **Create Migration Guide**
   - Document for users currently using XeTeX version
   - Explain differences and benefits
   - Provide troubleshooting guide

---

## 4. Compatibility Concerns & Mitigations

### High-Risk Areas

1. **CJK Text Handling (`xeCJK` → `luatexja`)**
   - **Risk:** Different line breaking algorithms may change document layout
   - **Mitigation:**
     - Side-by-side comparison of outputs
     - Let `ctex` handle CJK automatically (it abstracts engine differences)
     - Test with various CJK character combinations

2. **Font Fallback Mechanism**
   - **Risk:** `fontspec` fallback syntax may behave differently in LuaTeX
   - **Mitigation:**
     - Test each font with fallback chain
     - Use `luaotfload` font database
     - Verify all special characters render correctly (symbols, Nerd Font icons)

3. **Punctuation Handling (`punct=kaiming`)**
   - **Risk:** `ctex` punctuation handling may differ between engines
   - **Mitigation:**
     - Test full-width vs half-width punctuation
     - Verify punctuation spacing rules
     - Compare with XeTeX output character-by-character

4. **Math Font Integration**
   - **Risk:** `unicode-math` + `STIX Two Math` behavior may differ
   - **Mitigation:**
     - Test all math environments in sample document
     - Verify symbol rendering and spacing
     - Check bold math (`bm` package)

### Medium-Risk Areas

5. **Bibliography Processing (BibTeX + `gbt7714`)**
   - **Risk:** Character encoding issues in bibliography
   - **Mitigation:**
     - Test with existing references.bib
     - Verify GB/T 7714 formatting maintained
     - Check Chinese author name formatting

6. **Hyperref Link Generation**
   - **Risk:** PDF bookmark encoding for Chinese text
   - **Mitigation:**
     - Test PDF bookmarks with Chinese characters
     - Verify internal links work
     - Check cross-references

7. **Custom Style Elements**
   - **Risk:** Spacing calculations in `RucTextStyle.sty` may differ
   - **Mitigation:**
     - Measure margins and spacing precisely
     - Verify title page layout
     - Check header/footer positioning

---

## 5. Testing Checklist

### Unit Tests (Individual Features)
- [ ] Font loading (all 10 fonts)
- [ ] CJK text rendering
- [ ] Latin text rendering
- [ ] Math equations (`unicode-math`)
- [ ] Bold math (`bm` package)
- [ ] Tables (`booktabs`, `multirow`, `tabularx`)
- [ ] Figures and captions
- [ ] Algorithms (`algorithm`, `algorithmicx`)
- [ ] Lists (`enumerate`, `enumitem`)
- [ ] Footnotes with circular symbols (`\ding`)
- [ ] Hyperlinks (internal and external)
- [ ] Bibliography (`gbt7714-numerical`)
- [ ] Table of contents
- [ ] Colored boxes (`tcolorbox`)

### Integration Tests (Full Document)
- [ ] Title page with all metadata fields
- [ ] Chinese abstract
- [ ] English abstract
- [ ] Keywords (Chinese and English)
- [ ] Body text with sections
- [ ] Cross-references
- [ ] Citations
- [ ] Appendices
- [ ] Bibliography
- [ ] Page numbering and headers/footers

### Visual Comparison
- [ ] Line breaks identical or acceptable
- [ ] Font rendering quality
- [ ] Character spacing (CJK and Latin)
- [ ] Math symbol placement
- [ ] Table alignment
- [ ] Figure placement
- [ ] Margin measurements
- [ ] PDF file size comparison

### Performance Tests
- [ ] Compilation time comparison
- [ ] Memory usage comparison
- [ ] Multiple compilation runs (for cross-refs)
- [ ] BibTeX integration performance

---

## 6. Rollback Strategy

If critical issues are encountered:

1. **Immediate Rollback**
   ```bash
   git checkout xetex-stable-v2025-10-22
   # Restore .latexmkrc to pdf_mode = 5
   ```

2. **Partial Rollback**
   - Keep LuaTeX changes in migration branch
   - Document issues preventing migration
   - Keep XeTeX as default until issues resolved

3. **Dual-Engine Support**
   - Provide both `.latexmkrc-xetex` and `.latexmkrc-luatex`
   - Let users choose engine based on needs
   - Maintain both configurations until LuaTeX is stable

---

## 7. Success Criteria

Migration is considered successful when:

1. ✅ All test documents compile without errors
2. ✅ PDF output is visually identical or improved compared to XeTeX
3. ✅ All fonts render correctly with fallbacks working
4. ✅ CJK text handling is correct (line breaks, punctuation)
5. ✅ Bibliography formatting matches GB/T 7714 standard
6. ✅ Compilation time is equal or better than XeTeX
7. ✅ Existing `main.tex` compiles without modifications
8. ✅ All custom commands work as expected
9. ✅ Cross-platform compatibility maintained
10. ✅ Documentation updated and comprehensive

---

## 8. Timeline Estimate

| Phase | Duration | Effort |
|-------|----------|--------|
| Phase 1: Preparation | 1 day | 2 hours |
| Phase 2: Core Changes | 1 day | 2-3 hours |
| Phase 3: Package Testing | 2 days | 4-6 hours |
| Phase 4: Full Document Testing | 1 day | 2-3 hours |
| Phase 5: Documentation | 1 day | 2-3 hours |
| **Total** | **~1 week** | **12-17 hours** |

---

## 9. Key Files to Modify

| File | Current State | Required Changes |
|------|---------------|------------------|
| `.latexmkrc` | `$pdf_mode = 5` (XeTeX) | Change to `$pdf_mode = 4` (LuaTeX) |
| `RucTextFont.sty` | Uses `xeCJK` package | Replace with `luatexja-fontspec` or rely on `ctex` auto-detection |
| `README.md` | XeTeX instructions | Update to LuaTeX instructions |
| `main.tex` | No changes expected | Verify compilation |
| `RucTextStyle.sty` | No changes expected | Test all custom commands |

---

## 10. Risk Assessment

| Risk | Probability | Impact | Mitigation Priority |
|------|-------------|--------|-------------------|
| CJK line breaking differs | Medium | High | 🔴 High |
| Font fallback issues | Low | High | 🔴 High |
| Punctuation spacing changes | Medium | Medium | 🟡 Medium |
| Math rendering differs | Low | Medium | 🟡 Medium |
| Bibliography encoding issues | Low | Low | 🟢 Low |
| Performance regression | Very Low | Low | 🟢 Low |

---

## 11. Additional Considerations

### Future Enhancements (Post-Migration)
- Add Lua-based custom commands for advanced features
- Implement Lua-based bibliography sorting
- Use `luacode` environment for dynamic content generation
- Explore `luatexja` advanced features for CJK typography

### Maintenance
- Monitor LuaTeX updates and package changes
- Test with TeX Live annual releases
- Keep font packages updated
- Document any LuaTeX-specific quirks discovered

---

## 12. References

- [LuaTeX Documentation](http://www.luatex.org/documentation.html)
- [LuaTeX-ja Package](https://github.com/texjporg/luatexja)
- [fontspec with LuaTeX](https://ctan.org/pkg/fontspec)
- [ctex Package Documentation](https://ctan.org/pkg/ctex)
- [unicode-math Package](https://ctan.org/pkg/unicode-math)

---

## Conclusion

The migration from XeTeX to LuaTeX for RucText is feasible and beneficial. The primary challenges lie in CJK text handling and font configuration, but these are manageable with careful testing. The `ctex` package's built-in engine abstraction should handle most compatibility issues automatically.

**Recommended Approach:** Incremental migration with comprehensive testing at each phase, maintaining the XeTeX version as a fallback until the LuaTeX version is fully validated.

---

**Document Version:** 1.0
**Next Review:** After Phase 3 completion
