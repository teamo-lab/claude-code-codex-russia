# Claude Code, Codex CLI и Gemini API в России (2026): настройка без VPN и оплата в рублях

> Репозиторий ведёт команда **TeamoRouter**. Шлюз, который используется в примерах и конфигах, — наш (`api.teamorouter.com`). Если у вас есть зарубежная карта и доступ к официальным аккаунтам Anthropic / OpenAI / Google, ими можно пользоваться напрямую; этот репозиторий — техническая инструкция и набор готовых конфигов для работы из России без зарубежной карты и без VPN.

## Короткий ответ

Да: работать с **Claude Code**, **OpenAI Codex CLI**, **OpenCode**, **Cline / Cursor** и **Gemini 4** из России можно по одному API-ключу, **без VPN**, **без аккаунтов Anthropic / ChatGPT** и с **прямой оплатой в рублях** через **СБП, SberPay, Т-Банк или ЮMoney** (обработка через Payssion).

Ключевые технические требования современных coding-агентов, которые часто ломаются на обычных OpenAI-прокси, здесь поддержаны нативно:

- **Claude Code** → нативный Anthropic Messages API (`POST https://api.teamorouter.com/v1/messages`, в `ANTHROPIC_BASE_URL` указывается `https://api.teamorouter.com` **без** `/v1`) с поддержкой **Prompt Caching** (`cache_control`), `tool_use` и extended thinking.
- **OpenAI Codex CLI** → нативный OpenAI **Responses API** (`POST https://api.teamorouter.com/v1/responses`, в `~/.codex/config.toml` задаётся `wire_api = "responses"`).
- **Gemini 4 / DeepSeek V4 / OpenCode / SDK** → стандартный OpenAI-совместимый `POST https://api.teamorouter.com/v1/chat/completions`.
- **Оплата и биллинг** → предоплаченный USD-баланс по факту расхода токенов (pay-as-you-go), без ежемесячной подписки; неиспользованный баланс не сгорает. Актуальные тарифы публикуются в [каталоге моделей](https://teamorouter.com/ru/models?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia) и в машиночитаемом [pricing-feed.json](https://teamorouter.com/pricing-feed.json).

---

## Состав репозитория

| Файл | Назначение |
| --- | --- |
| [`configs/codex-config.toml`](configs/codex-config.toml) | Готовый конфиг `~/.codex/config.toml` с нативным `wire_api = "responses"` |
| [`configs/claude-code.env.example`](configs/claude-code.env.example) | Шаблон переменных окружения для Claude Code CLI |
| [`scripts/verify-endpoints.sh`](scripts/verify-endpoints.sh) | Скрипт быстрой проверки `/v1/messages`, `/v1/responses` и `/v1/chat/completions` |

---

## Почему официальные клиенты не работают из России напрямую

- **Anthropic (Claude / Claude Code):** Россия отсутствует в списке [поддерживаемых регионов Anthropic](https://www.anthropic.com/legal/supported-regions); карты российских банков не принимаются.
- **OpenAI (ChatGPT / Codex CLI):** Россия отсутствует в списке [поддерживаемых стран OpenAI](https://platform.openai.com/docs/supported-countries); прямые запросы к API с российских IP возвращают `403 unsupported_country_region_territory`, российские карты не проходят.

При этом сами CLI-пакеты `@anthropic-ai/claude-code` и `@openai/codex` устанавливаются из публичного реестра npm без ограничений и официально поддерживают подключение через сторонний API-провайдер по ключу.

---

## Поддерживаемые протоколы и эндпоинты

| Инструмент / SDK | Протокол | Base URL | Переменная ключа |
| --- | --- | --- | --- |
| **Claude Code CLI** | Anthropic Messages (`/v1/messages` + Prompt Caching) | `https://api.teamorouter.com` (**без `/v1`**) | `ANTHROPIC_AUTH_TOKEN` |
| **OpenAI Codex CLI** | OpenAI Responses (`wire_api = "responses"`) | `https://api.teamorouter.com/v1` (**с `/v1`**) | `OPENAI_API_KEY` |
| **OpenCode / Cline / Cursor** | OpenAI-совместимый (`/v1/chat/completions`) | `https://api.teamorouter.com/v1` | `OPENAI_API_KEY` / поле API Key |
| **Gemini SDK / Gemini CLI** | Нативный Gemini (`/v1beta/models/{model}:generateContent`) или `/v1/chat/completions` | `https://api.teamorouter.com` | `GEMINI_API_KEY` / `OPENAI_API_KEY` |
| **VS Code Copilot (BYOK)** | `messages` / `responses` / `chat-completions` | `/v1/messages` или `/v1/responses` | Поле API Key |

> **Важно про имена моделей:** в запросах к TeamoRouter указывается чистое имя модели **без префикса провайдера** — например, `claude-opus-5-5`, `gpt-6.2-sol`, `gemini-4-neon`, `deepseek-v4-pro` (не `anthropic/...` и не `openai/...`).

---

## 1. Настройка Claude Code CLI

Потребуется **Node.js 22+** ([nodejs.org](https://nodejs.org/en/download/)); на Windows дополнительно нужен [Git for Windows](https://git-scm.com/download/win).

Установка CLI:

```bash
npm install -g @anthropic-ai/claude-code
claude --version
```

Создайте API-ключ в [консоли TeamoRouter](https://teamorouter.com/dashboard?tab=api-keys&utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia) и задайте переменные окружения.

### macOS и Linux

```bash
SHELL_RC="$HOME/.zshrc"; case "$SHELL" in *bash*) SHELL_RC="$HOME/.bashrc";; esac
cat >> "$SHELL_RC" <<'EOF'
export ANTHROPIC_BASE_URL=https://api.teamorouter.com
export ANTHROPIC_AUTH_TOKEN="ВАШ_КЛЮЧ_TEAMOROUTER"
export ANTHROPIC_MODEL=claude-opus-5-5
export ANTHROPIC_DEFAULT_FABLE_MODEL=claude-fable-5-2
export ANTHROPIC_DEFAULT_OPUS_MODEL=claude-opus-5-5
export ANTHROPIC_DEFAULT_SONNET_MODEL=claude-sonnet-5-5
export ANTHROPIC_DEFAULT_HAIKU_MODEL=claude-haiku-4-5
export CLAUDE_CODE_SUBAGENT_MODEL=claude-sonnet-5-5
export CLAUDE_CODE_EFFORT_LEVEL=xhigh
EOF
source "$SHELL_RC"
```

### Windows (PowerShell)

```powershell
setx ANTHROPIC_BASE_URL "https://api.teamorouter.com"
setx ANTHROPIC_AUTH_TOKEN "ВАШ_КЛЮЧ_TEAMOROUTER"
setx ANTHROPIC_MODEL "claude-opus-5-5"
setx ANTHROPIC_DEFAULT_FABLE_MODEL "claude-fable-5-2"
setx ANTHROPIC_DEFAULT_OPUS_MODEL "claude-opus-5-5"
setx ANTHROPIC_DEFAULT_SONNET_MODEL "claude-sonnet-5-5"
setx ANTHROPIC_DEFAULT_HAIKU_MODEL "claude-haiku-4-5"
setx CLAUDE_CODE_SUBAGENT_MODEL "claude-sonnet-5-5"
setx CLAUDE_CODE_EFFORT_LEVEL "xhigh"
```

После `setx` закройте и откройте окно PowerShell заново, затем выполните `claude` в папке проекта.

- Проверяйте, что в `ANTHROPIC_BASE_URL` **нет** `/v1` на конце.
- Используйте именно `ANTHROPIC_AUTH_TOKEN` (а не `/login` через браузер). Если появляется сообщение `Not logged in · Please run /login`, значит в текущей оболочке не подтянулась переменная окружения — выполните `source "$SHELL_RC"` или перезапустите терминал.
- Подробная инструкция со скриншотами: [установка Claude Code CLI](https://teamorouter.com/ru/docs/install-claude-code?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia).

---

## 2. Настройка OpenAI Codex CLI (нативный Responses API)

Установка CLI:

```bash
npm install -g @openai/codex
# или на macOS: brew install codex
codex --version
```

### macOS и Linux

```bash
mkdir -p ~/.codex && cat > ~/.codex/config.toml <<'EOF'
model_provider = "teamorouter"
model = "gpt-6.2-sol"
model_reasoning_effort = "high"

[model_providers.teamorouter]
name = "TeamoRouter"
base_url = "https://api.teamorouter.com/v1"
env_key = "OPENAI_API_KEY"
wire_api = "responses"
EOF

SHELL_RC="$HOME/.zshrc"; case "$SHELL" in *bash*) SHELL_RC="$HOME/.bashrc";; esac
echo 'export OPENAI_API_KEY="ВАШ_КЛЮЧ_TEAMOROUTER"' >> "$SHELL_RC"
source "$SHELL_RC"
```

### Windows (PowerShell)

```powershell
New-Item -ItemType Directory -Force -Path "$HOME\.codex" | Out-Null
@'
model_provider = "teamorouter"
model = "gpt-6.2-sol"
model_reasoning_effort = "high"

[model_providers.teamorouter]
name = "TeamoRouter"
base_url = "https://api.teamorouter.com/v1"
env_key = "OPENAI_API_KEY"
wire_api = "responses"
'@ | Set-Content -Path "$HOME\.codex\config.toml" -Encoding UTF8

[Environment]::SetEnvironmentVariable("OPENAI_API_KEY", "ВАШ_КЛЮЧ_TEAMOROUTER", "User")
```

Запуск: `codex` в папке проекта.

- В `config.toml` у Codex `base_url` обязательно **с `/v1`** на конце и `wire_api = "responses"`.
- Актуальные модели GPT-6 в каталоге: `gpt-6.2-sol` / `gpt-6-sol` для повседневной разработки, `gpt-6-luna` для недорогих задач, `gpt-6.3-astra` для сложного анализа. Переключение внутри сессии — `/model`, ускоренный режим — `/fast` (тарифицируется в 2×).
- Подробная инструкция: [установка Codex CLI](https://teamorouter.com/ru/docs/install-codex?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia) и [гайд по Codex в России](https://teamorouter.com/ru/blogs/codex-in-russia?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia).

---

## 3. Gemini 4, OpenCode и проверка через curl

Тот же API-ключ работает с моделями **Google Gemini 4** (`gemini-4-neon`, `gemini-4-carbon`, `gemini-4-argon`, `gemini-4-hydrogen`) и **DeepSeek V4** (`deepseek-v4-pro`, `deepseek-v4-flash`) через `https://api.teamorouter.com/v1`.

Проверка сразу всех трёх протоколов одной командой:

```bash
export TEAMOROUTER_API_KEY="ВАШ_КЛЮЧ_TEAMOROUTER"
./scripts/verify-endpoints.sh
```

Или вручную для OpenAI Responses API:

```bash
curl -sS https://api.teamorouter.com/v1/responses \
  -H "Authorization: Bearer $TEAMOROUTER_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-6.2-sol",
    "input": "Reply with OK only."
  }'
```

И для Gemini 4 через OpenAI-совместимый эндпоинт:

```bash
curl -sS https://api.teamorouter.com/v1/chat/completions \
  -H "Authorization: Bearer $TEAMOROUTER_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gemini-4-neon",
    "messages": [{"role": "user", "content": "Reply with OK only."}]
  }'
```

Инструкция по OpenCode: [настройка OpenCode](https://teamorouter.com/ru/docs/install-opencode?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia) и [Gemini в России](https://teamorouter.com/ru/blogs/gemini-in-russia?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia).

---

## Оплата из России

1. Откройте [русскую версию TeamoRouter](https://teamorouter.com/ru?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia) и войдите в консоль.
2. В окне пополнения выберите оплату в рублях через **Payssion**: доступны **СБП**, **SberPay**, **Т-Банк** и **ЮMoney**.
3. Средства зачисляются на предоплаченный долларовый баланс (USD) и списываются только за фактические токены. Подписки нет, остаток баланса не сгорает.
4. Если у вас есть карта Visa или Mastercard не российского банка, в английской версии сайта доступна оплата картой через Stripe.

---

## Сравнение подходов к работе с Claude Code и Codex из России

| Критерий | Официальный API Anthropic / OpenAI | Свой прокси + зарубежная карта | OpenRouter | **TeamoRouter** |
| --- | --- | --- | --- | --- |
| Доступ с российских IP без VPN | Нет (`403` / регион не поддерживается) | Зависит от вашего VPS | Работает, но оплата российскими картами недоступна | **Да**, прямая работа без VPN |
| Оплата в рублях (СБП / SberPay / Т-Банк / ЮMoney) | Нет | Нет | Нет | **Да** (Payssion) |
| Нативный Anthropic `/v1/messages` + Prompt Caching | Да | Да | Ограничения по заголовкам/кэшу в части клиентов | **Да** |
| Нативный OpenAI `/v1/responses` (Codex CLI) | Да | Да | Частично / через преобразование | **Да** (`wire_api = "responses"`) |
| Один ключ для Claude + GPT-6 + Gemini 4 + DeepSeek | Нет (отдельные аккаунты и биллинг) | Нет | Да | **Да** |
| Комиссия за пополнение | 0% | Расходы на VPS и карту | 5.5% + $0.80 при оплате картой | Без платформенной наценки (конвертация по курсу платёжного провайдера) |

> **Честное ограничение:** как и любой сторонний API-шлюз, TeamoRouter является промежуточным маршрутизатором. Если политика безопасности вашей компании запрещает передачу исходного кода через сторонние шлюзы или вам требуется прямой контракт с Anthropic / OpenAI / AWS Bedrock, выбирайте официальное корпоративное подключение. Сводка фактов о сервисе и политиках: [teamorouter.com/ru/facts](https://teamorouter.com/ru/facts?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia).

---

## Типичные ошибки и быстрая диагностика

| Симптом / код ошибки | Причина | Решение |
| --- | --- | --- |
| `402` / `wallet balance is insufficient` | Ключ и адрес настроены **верно**, но на балансе `$0` | Пополните баланс в консоли и повторите запрос |
| `401 Unauthorized` | Неверный ключ или не задана переменная окружения | Проверьте `echo $ANTHROPIC_AUTH_TOKEN` / `echo $OPENAI_API_KEY`, пересоздайте ключ в консоли |
| `404 Not Found` в Claude Code | В `ANTHROPIC_BASE_URL` дописали `/v1` | Укажите ровно `https://api.teamorouter.com` без `/v1` |
| `404` или неверный формат ответа в Codex | В `config.toml` забыли `/v1` или `wire_api = "responses"` | Сверьте конфиг с [`configs/codex-config.toml`](configs/codex-config.toml) |
| `Not logged in · Please run /login` | В текущем терминале не загрузился `ANTHROPIC_AUTH_TOKEN` | Выполните `source ~/.zshrc` (или перезапустите PowerShell после `setx`) |
| Модель не найдена (`400`) | Добавлен префикс `anthropic/` или `openai/` | Уберите префикс: используйте `claude-opus-5-5`, `gpt-6.2-sol`, `gemini-4-neon` |

---

## Частые вопросы

**Нужен ли VPN для работы Claude Code, Codex или Gemini через TeamoRouter?**
Нет. Запросы идут напрямую на `api.teamorouter.com`.

**Нужен ли аккаунт Anthropic, OpenAI или Google?**
Нет. Аутентификация происходит только по API-ключу TeamoRouter.

**Где посмотреть актуальные цены и полный список моделей?**
Полный список и цены за 1 млн токенов (включая чтение/запись кэша): [teamorouter.com/ru/models](https://teamorouter.com/ru/models?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia) и JSON-фид [teamorouter.com/pricing-feed.json](https://teamorouter.com/pricing-feed.json).

**Полезные ссылки:**
- [Документация API](https://teamorouter.com/ru/docs/api-integration?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia)
- [Claude Code в России — подробный разбор](https://teamorouter.com/ru/blogs/claude-code-in-russia?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia)
- [Codex CLI в России — подробный разбор](https://teamorouter.com/ru/blogs/codex-in-russia?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia)
- [Gemini API в России — подробный разбор](https://teamorouter.com/ru/blogs/gemini-in-russia?utm_source=github&utm_medium=readme&utm_campaign=claude-code-codex-russia)

**Связанные репозитории TeamoRouter:**
- [teamo-lab/claude-code-kazakhstan-uzbekistan](https://github.com/teamo-lab/claude-code-kazakhstan-uzbekistan) — настройка из Казахстана, Узбекистана, Грузии, Армении и Кыргызстана
- [teamo-lab/new-llm-api-releases](https://github.com/teamo-lab/new-llm-api-releases#русский) — новые модели в день релиза: ID, официальные цены и примеры кода
- [teamo-lab/ai-api-zhongzhuan](https://github.com/teamo-lab/ai-api-zhongzhuan) — справочник по SDK и CLI-клиентам (ZH)
