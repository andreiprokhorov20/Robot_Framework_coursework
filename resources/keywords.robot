*** Settings ***
Library    Browser
Resource   common.robot

*** Keywords ***

Open Login Page
    [Documentation]    Открыть страницу входа и дождаться загрузки
    New Page           ${BASE_URL}/login
    Wait For Elements State    css=.auth-page    visible    timeout=${TIMEOUT}

Fill Login Form
    [Documentation]    Ввести email и пароль в поля формы
    [Arguments]        ${email}    ${password}
    Fill Text    css=input[type="email"]       ${email}
    Fill Text    css=input[type="password"]    ${password}

Submit Login Form
    [Documentation]    Нажать кнопку Sign in
    Click    css=button[type="submit"]
    Sleep    2s

Open Registration Page
    [Documentation]    Открыть страницу регистрации
    New Page    ${BASE_URL}/register
    Wait For Elements State    css=.auth-page    visible    timeout=${TIMEOUT}


Submit Registration Form
    [Documentation]    Нажать кнопку Sign up
    Click    css=button[type="submit"]
    Sleep    2s


User Should Be Logged In
    [Documentation]    После входа появляется ссылка на профиль пользователя
    Wait For Elements State
    ...    css=a[href*="/@"]    visible    timeout=${TIMEOUT}

User Should See Error Message
    [Documentation]    Проверить, что появилось сообщение об ошибке
    Wait For Elements State
    ...    css=.error-messages    visible    timeout=${TIMEOUT}

User Should Be On Page
    [Documentation]    Проверить, что URL содержит нужную часть
    [Arguments]        ${expected_url_part}
    Get Url    contains    ${expected_url_part}


#REGISTRATION

Fill Registration Form
    [Documentation]    Заполнить форму регистрации
    [Arguments]        ${username}    ${email}    ${password}
    Fill Text    css=input[placeholder="Username"]    ${username}
    Fill Text    css=input[type="email"]              ${email}
    Fill Text    css=input[type="password"]           ${password}

User Should Be Registered And Logged In
    [Documentation]    После регистрации появляется ссылка на профиль
    Wait For Elements State
    ...    css=a[href*="/@"]    visible    timeout=${TIMEOUT}

Registration Error Should Be Visible
    [Documentation]    Проверить, что появилось сообщение об ошибке
    Wait For Elements State
    ...    css=ul.error-messages    visible    timeout=${TIMEOUT}

#ARTICLE

Login As Test User
    [Documentation]    Войти под тестовым пользователем
    Sleep     1s
    New Page           ${BASE_URL}/login
    Wait For Elements State    css=.auth-page    visible    timeout=${TIMEOUT}
    Fill Text    css=input[type="email"]       ${TEST_EMAIL}
    Fill Text    css=input[type="password"]    ${TEST_PASSWORD}
    Click        css=button[type="submit"]
    Wait For Elements State    css=a[href*="/@"]    visible    timeout=${TIMEOUT}

Open New Article Page
    [Documentation]    Открыть страницу создания статьи
    New Page    ${BASE_URL}/editor
    Wait For Elements State
    ...    css=input[placeholder="Article Title"]    visible    timeout=${TIMEOUT}

Fill Article Form
    [Documentation]    Заполнить форму создания статьи
    [Arguments]        ${title}    ${description}    ${body}    ${tags}
    Fill Text    css=input[placeholder="Article Title"]              ${title}
    Fill Text    css=input[placeholder="What's this article about?"]    ${description}
    Fill Text    css=textarea[placeholder="Write your article (in markdown)"]    ${body}
    Fill Text    css=input[placeholder="Enter tags"]                 ${tags}
    Keyboard Key    press    Enter

Publish Article
    [Documentation]    Нажать кнопку Publish Article
    Click    css=button[type="button"]
    Sleep    2s

Article Should Be Published
    [Documentation]    Проверить, что статья опубликована — открылась страница статьи
    Wait For Elements State
    ...    css=.article-page    visible    timeout=${TIMEOUT}

Article Should Appear In Feed
    [Documentation]    Проверить, что статья есть в глобальной ленте
    Go To    ${BASE_URL}
    Wait For Elements State
    ...    css=.article-preview    visible    timeout=${TIMEOUT}

Delete Article
    [Documentation]    Удалить текущую статью
    Click    css=.btn-outline-danger
    Sleep    2s