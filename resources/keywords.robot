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