*** Settings ***
Library    Browser
Resource   common.robot

*** Keywords ***

# ACTOR - исполнитель действий:

Login As Test User
    [Documentation]    Actor: авторизованный пользователь
    Sleep     1s
    New Page           ${BASE_URL}/login
    Wait For Elements State    css=.auth-page    visible    timeout=${TIMEOUT}
    Fill Text    css=input[type="email"]       ${TEST_EMAIL}
    Fill Text    css=input[type="password"]    ${TEST_PASSWORD}
    Click        css=button[type="submit"]
    Wait For Elements State    css=a[href*="/@"]    visible    timeout=${TIMEOUT}

# TASKS - действия пользователя:

Open Login Page
    [Documentation]    Task: Открыть страницу входа
    New Page           ${BASE_URL}/login
    Wait For Elements State    css=.auth-page    visible    timeout=${TIMEOUT}

Fill Login Form
    [Documentation]    Task: Ввести email и пароль в поля формы входа
    [Arguments]        ${email}    ${password}
    Fill Text    css=input[type="email"]       ${email}
    Fill Text    css=input[type="password"]    ${password}

Submit Login Form
    [Documentation]    Task: Нажать кнопку входа
    Click    css=button[type="submit"]
    Sleep    2s

Open Registration Page
    [Documentation]    Task: Открыть страницу регистрации
    Go To    ${BASE_URL}/register
    Wait For Elements State    css=.auth-page    visible    timeout=${TIMEOUT}

Fill Registration Form
    [Documentation]    Task: Заполнить форму регистрации
    [Arguments]        ${username}    ${email}    ${password}
    Fill Text    css=input[placeholder="Username"]    ${username}
    Fill Text    css=input[type="email"]              ${email}
    Fill Text    css=input[type="password"]           ${password}

Submit Registration Form
    [Documentation]    Task: Отправить форму регистрации
    Click    css=button[type="submit"]
    Sleep    2s

Open New Article Page
    [Documentation]    Task: Открыть страницу создания статьи
    New Page    ${BASE_URL}/editor
    Wait For Elements State
    ...    css=input[placeholder="Article Title"]    visible    timeout=${TIMEOUT}

Fill Article Form
    [Documentation]    Task: Заполнить форму создания статьи
    [Arguments]        ${title}    ${description}    ${body}    ${tags}
    Fill Text    css=input[placeholder="Article Title"]              ${title}
    Fill Text    css=input[placeholder="What's this article about?"]    ${description}
    Fill Text    css=textarea[placeholder="Write your article (in markdown)"]    ${body}
    Fill Text    css=input[placeholder="Enter tags"]                 ${tags}
    Keyboard Key    press    Enter

Publish Article
    [Documentation]    Task: Опубликовать статью
    Click    css=button[type="button"]
    Sleep    2s

Delete Article
    [Documentation]    Task: Удалить статью
    Click    css=.btn-outline-danger
    Sleep    2s

Open Settings Page
    [Documentation]    Task: Открыть страницу настроек профиля
    New Page    ${BASE_URL}/settings
    Wait For Elements State
    ...    css=.settings-page    visible    timeout=${TIMEOUT}

Update Profile Field
    [Documentation]    Task: Обновить поле профиля
    [Arguments]        ${selector}    ${value}
    Click               ${selector}
    Keyboard Key        press    Control+a
    Keyboard Input      type    ${value}

Save Settings
    [Documentation]    Task: Сохранить настройки профиля
    Click    css=button[type="submit"]
    Sleep    2s

Open Without Authorization
    [Documentation]    Task: Очистить cookies и открыть главную без авторизации
    New Context
    New Page    ${BASE_URL}
    Wait For Elements State    css=.navbar    visible    timeout=${TIMEOUT}

Logout
    [Documentation]    Task: Выйти из аккаунта
    Click    css=button.btn-outline-danger
    Sleep    2s


#QUESTIONS - что проверяем:


User Should Be Logged In
    [Documentation]    Question: пользователь авторизован?
    Wait For Elements State
    ...    css=a[href*="/@"]    visible    timeout=${TIMEOUT}

User Should See Error Message
    [Documentation]    Question: появилось сообщение об ошибке?
    Wait For Elements State
    ...    css=.error-messages    visible    timeout=${TIMEOUT}

User Should Be On Page
    [Documentation]    Question: пользователь на нужной странице?
    [Arguments]        ${expected_url_part}
    Get Url    contains    ${expected_url_part}

User Should Be Registered And Logged In
    [Documentation]    Question: после регистрации появилась ссылка на профиль?
    Wait For Elements State
    ...    css=a[href*="/@"]    visible    timeout=${TIMEOUT}

Registration Error Should Be Visible
    [Documentation]    Проверить, что появилось сообщение об ошибке
    Wait For Elements State
    ...    css=ul.error-messages    visible    timeout=${TIMEOUT}

Article Should Be Published
    [Documentation]    Question: статья успешно опубликована?
    Wait For Elements State
    ...    css=.article-page    visible    timeout=${TIMEOUT}

Article Should Appear In Feed
    [Documentation]    Question: статья отображается в ленте?
    Go To    ${BASE_URL}
    Wait For Elements State
    ...    css=.article-preview    visible    timeout=${TIMEOUT}

Settings Should Be Saved
    [Documentation]    Проверить, что настройки сохранены — редирект на профиль
    Wait For Elements State
    ...    css=a[href*="/@"]    visible    timeout=${TIMEOUT}

User Should Be Logged Out
    [Documentation]    Проверить, что пользователь вышел — видны кнопки Sign in и Sign up
    Wait For Elements State
    ...    text=Sign in    visible    timeout=${TIMEOUT}
    Get Element    text=Sign up