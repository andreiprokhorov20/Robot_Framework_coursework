*** Settings ***
Resource    ../resources/common.robot
Resource    ../resources/keywords.robot

Suite Setup       New Browser    ${BROWSER}    headless=False
Suite Teardown    Close Browser

*** Variables ***
${USERNAME}     newuser123
${EMAIL}        newuser123@example.com
${PASSWORD}     Password123

*** Test Cases ***

Тест 8 - Успешная регистрация нового пользователя
    [Documentation]
    ...    Preconditions: пользователь не зарегистрирован в системе
    ...    Test Data: Username: newuser123 Email: newuser123@example.com
    ...    Password: Password123
    ...    Expected Result: пользователь зарегистрирован и авторизован,
    ...    появляется ссылка на профиль

    Open Registration Page
    Fill Registration Form    ${USERNAME}    ${EMAIL}    ${PASSWORD}
    Submit Registration Form
    User Should Be Registered And Logged In

Тест 9 - Регистрация с пустым полем username
    [Documentation]
    ...    Preconditions: открыта страница регистрации
    ...    Test Data: Username: пусто Email: empty@example.com
    ...    Password: Password123
    ...    Expected Result: отображается сообщение об ошибке

    Open Registration Page
    Fill Registration Form    ${EMPTY}    empty@example.com    ${PASSWORD}
    Submit Registration Form
    Registration Error Should Be Visible

Тест 10 - Регистрация с пустым полем email
    [Documentation]
    ...    Preconditions: открыта страница регистрации
    ...    Test Data: Username: testuser3 Email: пусто
    ...    Password: Password123
    ...    Expected Result: отображается сообщение об ошибке

    Open Registration Page
    Fill Registration Form    testuser3    ${EMPTY}    ${PASSWORD}
    Submit Registration Form
    Registration Error Should Be Visible

Тест 11 - Регистрация с пустым полем password
    [Documentation]
    ...    Preconditions: открыта страница регистрации
    ...    Test Data: Username: testuser4 Email: testuser4@example.com
    ...    Password: пусто
    ...    Expected Result: отображается сообщение об ошибке

    Open Registration Page
    Fill Registration Form    testuser4    testuser4@example.com    ${EMPTY}
    Submit Registration Form
    Registration Error Should Be Visible