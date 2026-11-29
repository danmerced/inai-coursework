# Microsoft Access

На Windows с установленным Microsoft Access откройте PowerShell в этой папке:

```powershell
powershell -ExecutionPolicy RemoteSigned -File .\build-access.ps1
```

Откройте одну из созданных баз в папке `databases`: FruitDelivery, AddressSchoolLibrary, Payroll, Commerce. Таблицы, связи, сохранённые запросы, базовые формы и отчёты создаются на учебных данных. Существующие базы не перезаписываются.

Диаграммы зарплат, макросы кнопок и подчинённые формы оформляются отдельно средствами Access.
