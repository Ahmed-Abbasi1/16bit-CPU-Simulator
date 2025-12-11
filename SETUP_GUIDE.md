# Setup Guide for 16-Bit CPU Simulator

## Prerequisites Installation

### 1. Visual Studio Installation

1. Download **Visual Studio 2019** or **Visual Studio 2022** Community Edition
   - Link: https://visualstudio.microsoft.com/downloads/

2. During installation, select:
   - ✅ **Desktop development with C++**
   - ✅ **MASM (x86 & x64)** under Individual Components
   - ✅ **Windows 10 SDK**

3. Complete the installation and restart your computer if prompted.

---

### 2. Irvine32 Library Setup

#### Step 2.1: Download Irvine32

1. Visit: http://www.asmirvine.com/
2. Navigate to **Download** section
3. Download the **Irvine32 Library** package
4. Extract the downloaded ZIP file

#### Step 2.2: Install Irvine32

1. Create directory: `C:\Irvine`

2. Copy the following files to `C:\Irvine`:
   - `Irvine32.inc`
   - `Irvine32.lib`
   - `Irvine32.dll`
   - `Kernel32.lib` (if included)
   - `User32.lib` (if included)

3. Add to System PATH (optional but recommended):
   - Right-click **This PC** → **Properties**
   - Click **Advanced system settings**
   - Click **Environment Variables**
   - Under **System variables**, find **Path**
   - Click **Edit** → **New**
   - Add: `C:\Irvine`
   - Click **OK** on all windows

---

## Project Setup

### Option 1: Using Provided Solution Files

1. **Open the project:**
   ```
   Double-click: CPUSimulator.sln
   ```

2. **Verify Irvine32 paths:**
   - Right-click project in Solution Explorer
   - Select **Properties**
   - Go to **Configuration Properties**
   
   **For all configurations (Debug/Release):**
   
   - **C/C++** → **General** → **Additional Include Directories**
     - Should contain: `C:\Irvine;$(ProjectDir);%(AdditionalIncludeDirectories)`
   
   - **Linker** → **General** → **Additional Library Directories**
     - Should contain: `C:\Irvine;%(AdditionalLibraryDirectories)`
   
   - **Linker** → **Input** → **Additional Dependencies**
     - Should contain: `Irvine32.lib;kernel32.lib;user32.lib;...`

3. **Build the project:**
   - Select **Debug** or **Release** configuration
   - Select **x86** platform (NOT x64)
   - Press `Ctrl+Shift+B` or **Build** → **Build Solution**

4. **Run:**
   - Press `F5` (with debugging) or `Ctrl+F5` (without debugging)

---

### Option 2: Creating New Project from Scratch

If you want to set up a new Visual Studio project:

1. **Create New Project:**
   - File → New → Project
   - Select **Console App (C++)**
   - Name: `CPUSimulator`
   - Location: Choose your folder
   - Click **Create**

2. **Configure for MASM:**
   - Right-click project → **Build Dependencies** → **Build Customizations**
   - Check ✅ **masm(.targets, .props)**
   - Click **OK**

3. **Add Source Files:**
   - Copy all files from the provided `src/` folder
   - In Solution Explorer, right-click project → **Add** → **Existing Item**
   - Add all `.cpp` and `.h` files

4. **Add Assembly Files:**
   - Right-click project → **Add** → **Existing Item**
   - Change file filter to **All Files (*.*)**
   - Select all `.asm` files from `src/asm/`
   - For each `.asm` file:
     - Right-click → **Properties**
     - **Item Type**: Microsoft Macro Assembler
     - **Excluded From Build**: No

5. **Configure Project Properties** (follow Option 1, step 2)

6. **Build and Run**

---

## Verification Steps

### Test 1: Build Test

1. Open Visual Studio
2. Load `CPUSimulator.sln`
3. Build the project (Ctrl+Shift+B)
4. Look for: **Build succeeded** in Output window
5. Check for 0 errors

### Test 2: Run Test

1. Press `Ctrl+F5` to run
2. You should see:
   ```
   ╔════════════════════════════════════════════════════════╗
   ║     16-BIT CPU SIMULATOR - ASSEMBLY ACCELERATED       ║
   ╚════════════════════════════════════════════════════════╝
   ```

3. Try option 3 (Load Sample Program)
4. Then option 6 (Run)
5. You should see register and flag updates

---

## Common Issues & Solutions

### Issue 1: "Cannot open Irvine32.lib"

**Solution:**
- Verify `C:\Irvine\Irvine32.lib` exists
- Check project properties → Linker → Additional Library Directories
- Ensure `C:\Irvine` is included

### Issue 2: "unresolved external symbol _ASM_Add"

**Solution:**
- Verify `.asm` files are included in project
- Check each `.asm` file properties:
  - Item Type: Microsoft Macro Assembler
  - Excluded From Build: No
- Rebuild entire solution (Build → Rebuild Solution)

### Issue 3: "MASM not installed"

**Solution:**
- Rerun Visual Studio Installer
- Modify installation
- Check: C++ build tools → MASM

### Issue 4: "Error A2008: syntax error"

**Solution:**
- Ensure MASM include paths contain `C:\Irvine`
- Check assembly file syntax
- Verify `INCLUDE Irvine32.inc` is at top of each `.asm` file

### Issue 5: Platform target mismatch

**Solution:**
- Ensure platform is set to **x86** (Win32), NOT x64
- Irvine32 is 32-bit only
- Change platform dropdown in toolbar to **x86**

### Issue 6: "Irvine32.dll not found" when running

**Solution:**
- Copy `Irvine32.dll` to output directory:
  - `Debug\Irvine32.dll`
  - `Release\Irvine32.dll`
- OR add `C:\Irvine` to system PATH (see Setup Step 2.2.3)

---

## Building from Command Line

If you prefer command-line build:

```cmd
:: Open Developer Command Prompt for VS
:: Navigate to project directory
cd "path\to\terminal"

:: Build
msbuild CPUSimulator.sln /p:Configuration=Release /p:Platform=x86

:: Run
cd Release
CPUSimulator.exe
```

---

## Project Configuration Summary

| Setting | Value |
|---------|-------|
| Platform | Win32 (x86) |
| Configuration | Debug / Release |
| Include Directories | `C:\Irvine;$(ProjectDir)` |
| Library Directories | `C:\Irvine` |
| Additional Dependencies | `Irvine32.lib;kernel32.lib;user32.lib;...` |
| MASM Include Paths | `C:\Irvine` |
| Character Set | Unicode |
| C++ Standard | C++17 or later |

---

## Next Steps

After successful setup:

1. ✅ Read `README.md` for usage instructions
2. ✅ Try the sample programs in `tests/` folder
3. ✅ Explore the CPU simulator features
4. ✅ Write your own assembly programs
5. ✅ Study the C++ and Assembly source code

---

## Support

If you encounter issues:

1. Check this setup guide thoroughly
2. Verify all prerequisites are installed
3. Review the troubleshooting section
4. Check Visual Studio Output window for detailed errors
5. Consult course instructor or TA

---

**Good luck with your CPU simulator! 🚀**
