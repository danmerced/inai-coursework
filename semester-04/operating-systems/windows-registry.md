# Настройки Windows через реестр


```bat
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v HideFileExt
```


```bat
reg add "HKCU\Software\INAI_OS_Lab" /v DemoSetting /t REG_DWORD /d 1
reg query "HKCU\Software\INAI_OS_Lab"
reg export "HKCU\Software\INAI_OS_Lab" "%TEMP%\inai-os-demo.reg" /y
reg delete "HKCU\Software\INAI_OS_Lab" /f
```

