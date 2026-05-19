*** Settings ***
Resource    ../resources/common.robot
Resource    ../resources/keywords.robot

Suite Setup       New Browser    ${BROWSER}    headless=False
Suite Teardown    Close Browser

*** Variables ***
${VALID_EMAIL}       test@example.com
${VALID_PASSWORD}    Password123

*** Test Cases ***

Тест 3 - Успешный логин с валидными данными
    [Documentation]
    ...    Preconditions: пользователь зарегистрирован в системе
    ...    Test Data: Email: test@example.com Password: Password123
    ...    Expected Result: пользователь авторизован, переход на главную

    Open Login Page
    Fill Login Form       ${VALID_EMAIL}    ${VALID_PASSWORD}
    Submit Login Form
    User Should Be Logged In

Тест 4 - Логин с неверным паролем
    [Documentation]
    ...    Preconditions: сайт открыт, страница логина доступна
    ...    Test Data: Email: test@example.com Password: wrongpassword
    ...    Expected Result: отображается сообщение об ошибке

    Open Login Page
    Fill Login Form       ${VALID_EMAIL}    wrongpassword
    Submit Login Form
    User Should See Error Message

Тест 5 - Логин с пустым email
    [Documentation]
    ...    Preconditions: сайт открыт, страница логина доступна
    ...    Test Data: Email: пусто Password: Password123
    ...    Expected Result: отображается сообщение об ошибке

    Open Login Page
    Fill Login Form       ${EMPTY}    ${VALID_PASSWORD}
    Submit Login Form
    User Should See Error Message

Тест 6 - Логин с пустым паролем
    [Documentation]
    ...    Preconditions: сайт открыт, страница логина доступна
    ...    Test Data: Email: test@example.com Password: пусто
    ...    Expected Result: отображается сообщение об ошибке

    Open Login Page
    Fill Login Form       ${VALID_EMAIL}    ${EMPTY}
    Submit Login Form
    User Should See Error Message

Тест 7 - Логин с несуществующим email
    [Documentation]
    ...    Preconditions: сайт открыт, страница логина доступна
    ...    Test Data: Email: nonexistent@example.com Password: Password123
    ...    Expected Result: отображается сообщение об ошибке

    Open Login Page
    Fill Login Form       nonexistent@example.com    ${VALID_PASSWORD}
    Submit Login Form
    User Should See Error Message