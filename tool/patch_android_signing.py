"""Sửa file build.gradle do `flutter create` sinh ra để bản release được ký bằng
khóa upload lấy từ biến môi trường (GitHub Secrets). Không có biến KEYSTORE_PATH
thì vẫn ký bằng khóa debug như mặc định."""
import pathlib
import sys

app = pathlib.Path("android/app")
kts = app / "build.gradle.kts"
groovy = app / "build.gradle"

if kts.exists():
    path = kts
    signing = '''    signingConfigs {
        create("release") {
            val ks = System.getenv("KEYSTORE_PATH")
            if (ks != null) {
                storeFile = file(ks)
                storePassword = System.getenv("KEYSTORE_PASSWORD")
                keyAlias = System.getenv("KEY_ALIAS")
                keyPassword = System.getenv("KEY_PASSWORD")
            }
        }
    }

'''
    old_line = 'signingConfig = signingConfigs.getByName("debug")'
    new_line = ('signingConfig = if (System.getenv("KEYSTORE_PATH") != null) '
                'signingConfigs.getByName("release") else signingConfigs.getByName("debug")')
elif groovy.exists():
    path = groovy
    signing = '''    signingConfigs {
        release {
            if (System.getenv("KEYSTORE_PATH") != null) {
                storeFile file(System.getenv("KEYSTORE_PATH"))
                storePassword System.getenv("KEYSTORE_PASSWORD")
                keyAlias System.getenv("KEY_ALIAS")
                keyPassword System.getenv("KEY_PASSWORD")
            }
        }
    }

'''
    old_line = "signingConfig signingConfigs.debug"
    new_line = ('signingConfig System.getenv("KEYSTORE_PATH") != null ? '
                'signingConfigs.release : signingConfigs.debug')
else:
    sys.exit("Không tìm thấy android/app/build.gradle(.kts)")

text = path.read_text(encoding="utf-8")
if "KEYSTORE_PATH" in text:
    print("Đã sửa từ trước, bỏ qua.")
    sys.exit(0)
if "    buildTypes {" not in text or old_line not in text:
    sys.exit(f"Cấu trúc {path} khác dự kiến, cần sửa script.\n{text}")
text = text.replace("    buildTypes {", signing + "    buildTypes {", 1)
text = text.replace(old_line, new_line, 1)
path.write_text(text, encoding="utf-8")
print(f"Đã cấu hình ký release trong {path}")
