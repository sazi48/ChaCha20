# ChaCha20 · C++ & x86 Assembly

[English](#english) · [Русский](#русский)

## English

This Windows console application encrypts a file with ChaCha20 and decrypts it back to its original bytes. I wrote the file handling and block processing in C++ and the ChaCha20 block function in 32-bit x86 assembly.

| File | Role |
| --- | --- |
| [main.cpp](ChAcHa/main.cpp) | Reads and writes files, initializes the cipher state and applies the keystream to the data. |
| [ChaCha20.asm](ChAcHa/ChaCha20.asm) | Generates a 64-byte keystream block using Microsoft Macro Assembler (MASM). |
| [ChaCha20.h](ChAcHa/ChaCha20.h) | Declares the interface between C++ and assembly. |
| [input.txt](ChAcHa/input.txt) | Contains the 114-byte test message from [RFC 8439, section 2.4.2](https://www.rfc-editor.org/rfc/rfc8439#section-2.4.2). |

### Run the demo

1. Open [ChAcHa.slnx](ChAcHa.slnx) in Visual Studio with C++, MSVC v145 and MASM installed.
2. Select **Debug** and **x86 (Win32)**. Set the working directory to the [ChAcHa](ChAcHa/) folder containing `input.txt`.
3. Run the application. It writes the ciphertext to `encrypted.bin` and the recovered plaintext to `decrypted.txt`. Each run overwrites both output files.
4. Compare the original and recovered files from the same directory in PowerShell.

```powershell
fc.exe /b input.txt decrypted.txt
```

### What I checked

I tested the block function against nine reference cases, checking all 64 bytes in each case. The file demo also matched the published ciphertext byte for byte. After decryption, all 114 bytes matched the original file.

The test message crosses a block boundary. The first block covers 64 bytes, and the second supplies the remaining 50. That makes this short example useful for checking both the counter increment and the handling of a partial final block.

### Where Poly1305 fits in

ChaCha20 encrypts the data. Poly1305 produces a 16-byte authentication tag that allows the recipient to detect changes to the ciphertext or associated data. Associated data can include a message header that needs to remain readable.

**This repository implements ChaCha20 only.** In a separate experiment, I used Python’s [cryptography library](https://cryptography.io/en/latest/hazmat/primitives/aead/#cryptography.hazmat.primitives.ciphers.aead.ChaCha20Poly1305) to examine ChaCha20-Poly1305. With the same test message, key and nonce, changing only the associated data left the 114 ciphertext bytes unchanged but produced a different 16-byte tag. The library returned 130 bytes in total.

### Why the same function works twice

ChaCha20 combines the input with a keystream using XOR. Applying the same keystream a second time restores the input because `(data XOR stream) XOR stream = data`. That is why the demo calls the same file-processing function for encryption and decryption.

> **Educational use only.** The demo uses a fixed test key and nonce and provides no authentication. For real data, use a maintained authenticated encryption library and a unique nonce for each message encrypted with the same key.

[ChaCha20-Poly1305 specification · RFC 8439, section 2.8](https://www.rfc-editor.org/rfc/rfc8439#section-2.8)

---

## Русский

Консольная программа для Windows шифрует файл с помощью ChaCha20 и восстанавливает его исходное содержимое. На C++ я реализовал работу с файлами и обработку данных по блокам. Блочную функцию ChaCha20 написал на 32-битном ассемблере x86.

| Файл | Назначение |
| --- | --- |
| [main.cpp](ChAcHa/main.cpp) | Читает и записывает файлы, формирует начальное состояние шифра и применяет гамму к данным. |
| [ChaCha20.asm](ChAcHa/ChaCha20.asm) | Генерирует 64-байтный блок гаммы. Для сборки используется Microsoft Macro Assembler (MASM). |
| [ChaCha20.h](ChAcHa/ChaCha20.h) | Содержит объявления для вызова ассемблерной функции из C++. |
| [input.txt](ChAcHa/input.txt) | Содержит контрольное сообщение длиной 114 байт из [раздела 2.4.2 RFC 8439](https://www.rfc-editor.org/rfc/rfc8439#section-2.4.2). |

### Как запустить программу

1. Откройте [ChAcHa.slnx](ChAcHa.slnx) в Visual Studio с установленными компонентами C++, MSVC v145 и MASM.
2. Выберите конфигурацию **Debug** и платформу **x86 (Win32)**. Укажите рабочим каталогом папку [ChAcHa](ChAcHa/) с файлом `input.txt`.
3. Запустите программу. Она запишет шифртекст в `encrypted.bin`, а восстановленный текст — в `decrypted.txt`. При каждом запуске оба выходных файла перезаписываются.
4. Для побайтового сравнения исходного и расшифрованного файлов выполните в той же папке команду PowerShell.

```powershell
fc.exe /b input.txt decrypted.txt
```

### Что я проверил

Я проверил блочную функцию на девяти эталонных наборах, сравнив все 64 байта в каждом случае. В файловом примере шифртекст побайтно совпал с опубликованным образцом. После расшифровки все 114 байт совпали с исходным файлом.

Контрольное сообщение занимает два блока. Первый блок гаммы обрабатывает 64 байта, второй — оставшиеся 50. На таком коротком примере можно проверить и переход к следующему значению счётчика, и обработку неполного последнего блока.

### Зачем нужен Poly1305

ChaCha20 шифрует данные. Poly1305 формирует 16-байтный тег аутентификации, по которому получатель может обнаружить изменения в шифртексте или связанных данных. Например, связанными данными может быть заголовок сообщения, который должен оставаться доступным для чтения.

**В этом репозитории реализован только ChaCha20.** В отдельном эксперименте я использовал [библиотеку cryptography для Python](https://cryptography.io/en/latest/hazmat/primitives/aead/#cryptography.hazmat.primitives.ciphers.aead.ChaCha20Poly1305), чтобы изучить работу ChaCha20-Poly1305. Я оставил контрольное сообщение, ключ и nonce прежними и изменил только связанные данные. Все 114 байт шифртекста остались прежними, а 16-байтный тег изменился. Всего библиотека вернула 130 байт.

### Почему одна функция шифрует и расшифровывает

ChaCha20 объединяет данные с гаммой с помощью операции XOR. Если повторно применить ту же гамму, получится исходное сообщение. Это свойство можно записать как `(данные XOR гамма) XOR гамма = данные`. Поэтому программа дважды вызывает одну и ту же функцию обработки файла.

> **Учебный пример.** В программе заданы фиксированный тестовый ключ и nonce. Она не проверяет подлинность данных. Для защиты реальных данных используйте библиотеку с поддержкой аутентифицированного шифрования и уникальный nonce для каждого сообщения, зашифрованного одним ключом.

[Описание ChaCha20-Poly1305 в разделе 2.8 RFC 8439](https://www.rfc-editor.org/rfc/rfc8439#section-2.8)
