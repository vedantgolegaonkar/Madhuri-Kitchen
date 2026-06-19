import os
import re
import glob

lib_path = "/home/theycallmegenius/Downloads/Herambh Software Technologies and Solutions/Products/Madhuri's Kitchen/lib"

# Matches: ScaffoldMessenger.of(context).showSnackBar( ... SnackBar( ... content: Text('something') ... ) ... );
# We'll use a regex that handles basic cases, but since dart code is multiline, we'll read the whole file content.

pattern = re.compile(
    r"ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*const\s*SnackBar\(\s*content:\s*Text\(([^)]+)\)[^)]*\)\s*,\s*\);|"
    r"ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content:\s*Text\(([^)]+)\)[^)]*\)\s*,\s*\);|"
    r"ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*(?:const\s*)?SnackBar\((?:[^)]*?)content:\s*Text\(([^)]+)\)(?:[^)]*?backgroundColor:\s*AppColors\.(success|danger|warning)Dark(?:[^)]*?))?\)[^)]*\);",
    re.MULTILINE | re.DOTALL
)

def process_file(filepath):
    with open(filepath, 'r') as f:
        content = f.read()

    original_content = content
    # A simpler approach: iterate over matches
    # We will do a generic replacement: 
    # find all ScaffoldMessenger...
    
    # Let's write a robust regex:
    # ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*(?:const\s*)?SnackBar\([\s\S]*?content:\s*Text\((.*?)\)[\s\S]*?\)\s*,\s*\);
    
    # Actually, let's just do a manual state machine parser for ScaffoldMessenger
    pass

def custom_replace(filepath):
    with open(filepath, 'r') as f:
        content = f.read()
    
    if "ScaffoldMessenger" not in content:
        return
        
    out = []
    i = 0
    changed = False
    
    # basic regex
    regex = re.compile(r"ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*(?:const\s*)?SnackBar\(([\s\S]*?)\)\s*(?:,\s*)?\);")
    
    def replacer(match):
        inner = match.group(1)
        # extract text
        text_match = re.search(r"content:\s*Text\((.*?)\)", inner, re.DOTALL)
        if not text_match:
            return match.group(0)
        text_val = text_match.group(1).strip()
        
        # Determine type
        if "danger" in inner.lower() or "error" in inner.lower():
            method = "showError"
        elif "success" in inner.lower():
            method = "showSuccess"
        else:
            method = "showInfo"
            
        return f"ToastHelper.{method}(context, {text_val});"

    new_content = regex.sub(replacer, content)
    
    if new_content != content:
        # Add import if needed
        if "import '../utils/toast_helper.dart';" not in new_content and "ToastHelper" in new_content:
            # find first import
            import_idx = new_content.find("import ")
            if import_idx != -1:
                # Calculate relative path
                depth = filepath.replace(lib_path, "").count("/") - 1
                prefix = "../" * depth if depth > 0 else "./"
                if depth == 0:
                    prefix = "utils/"
                elif depth == 1:
                    prefix = "../utils/"
                elif depth == 2:
                    prefix = "../../utils/"
                    
                import_stmt = f"import '{prefix}toast_helper.dart';\n"
                new_content = new_content[:import_idx] + import_stmt + new_content[import_idx:]
        
        with open(filepath, 'w') as f:
            f.write(new_content)
        print(f"Updated {filepath}")

for root, _, files in os.walk(lib_path):
    for file in files:
        if file.endswith(".dart"):
            custom_replace(os.path.join(root, file))
