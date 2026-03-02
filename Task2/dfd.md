# Data Flow Diagram

Контекст:
```mermaid
flowchart LR
    clinicStaff(["Сотрудник клиники"])
    fintechClient(["Клиент финтеха"])
    ba(["Бизнес-аналитик"])
    pharma(["Фармацевтика"])
    medtech(["Медоборудование"])

    system["Система «Будущее 2.0»"]

    clinicStaff -->|"Запись к врачу, расписание"| system
    system -->|"AI-диагноз, расписание"| clinicStaff

    fintechClient -->|"Платежи, кредиты, счёт"| system
    system -->|"Выписки, статусы транзакций"| fintechClient

    ba -->|"Аналитический запрос"| system
    system -->|"Отчёты, дашборды"| ba

    pharma -->|"Поставки, остатки лекарств"| system
    medtech -->|"Диагностические события"| system
```

Потоки данных между доменами:
```mermaid
flowchart TB
    clinicStaff(["Сотрудник клиники"])
    fintechClient(["Клиент финтеха"])
    ba(["Бизнес-аналитик"])
    pharma(["Партнер: Фарма"])
    medtech(["Партнер: Медоборудование"])

    clinic["Домен: Клиника"]
    fintech["Домен: Финтех"]
    ai["Домен: ИИ-сервисы"]
    dp["Data Platform"]
    ss["Портал самообслуживания"]

    clinicStaff -->|"запросы / расписание"| clinic
    clinic -->|"запрос AI-диагноза [HTTPS]"| ai
    ai -->|"результат диагностики [HTTPS]"| clinic

    clinic -->|"обезличенные события [Kafka]"| dp
    fintech -->|"финансовые события [Kafka]"| dp
    ai -->|"результаты инференса [Kafka]"| dp
    pharma -->|"pharma.events [Kafka]"| dp
    medtech -->|"equipment.events [Kafka]"| dp

    dp -->|"аналитические данные [SQL]"| ss

    fintechClient -->|"платежи, кредиты"| fintech
    ba -->|"запросы / отчёты"| ss
```

---

## Бизнес-сценарии

| Сценарий | Поток данных |
|---|---|
| Быстрая отчётность | Аналитик => Self Service UI => BFF => Dremio => Iceberg DB => результат |
| AI-диагностика | Сотрудник клиники => Clinic Backend => Inference API => Model Registry => диагноз врачу |
| Переобучение ML-модели | Kafka => Training Pipeline => ML Object Storage => Model Registry => Inference API |
| Интеграция нового сервиса с доменом (например, финтех) | Fintech Backend => Kafka => Airflow => Iceberg => Dremio => Портал. Изменений в других доменах — ноль |
| Подключение партнёра | Партнёр => `pharma.events` => Airflow => Iceberg => Dremio => Портал. Изменений в существующих системах — ноль |
