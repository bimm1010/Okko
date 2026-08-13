# Project Structure

Quy uoc cau truc thu muc hien tai cua app OKKO.

```text
okko/okko/
  Extentions/
    extentions.swift

  Model/
    Model.swift

  Views/
    ContentView.swift
    Components/
      LiquidBackgroundView.swift

  Assets.xcassets
  okkoApp.swift
```

## Quy uoc them file moi

- Model/data: dat trong `okko/okko/Model/`.
- Man hinh chinh/page: dat trong `okko/okko/Views/`.
- Component UI tai su dung: dat trong `okko/okko/Views/Components/`.
- Extension/helper SwiftUI: dat trong `okko/okko/Extentions/`.
- Asset hinh anh/mau: dat trong `okko/okko/Assets.xcassets`.

## Ghi chu

- `ContentView.swift` nen giu vai tro layout/man hinh, tranh nhoi model hoac helper dung chung vao file nay.
- Component nao co the dung lai o nhieu man hinh thi tach vao `Views/Components/`.
- Extension nhu `liquidGlass(...)` nen nam trong `Extentions/`, khong de chung voi component UI.
