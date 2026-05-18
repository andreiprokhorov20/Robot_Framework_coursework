*** Settings ***
Resource    ../resources/common.robot

Suite Setup       New Browser    ${BROWSER}    headless=False
Suite Teardown    Close Browser

*** Test Cases ***

Тест 1 - Главная страница открывается
    [Documentation]
    ...    Preconditions: сайт Conduit запущен на localhost:4100
    ...    Test Data: нет
    ...    Steps: открыть главную страницу
    ...    Expected Result: страница загружается, заголовок содержит Conduit,
    ...    логотип навигации отображается

    # Открываем главную страницу
    New Page    ${BASE_URL}

    # Ждём загрузки и проверяем заголовок
    Wait For Elements State    css=.navbar-brand    visible    timeout=${TIMEOUT}
    Get Title                  ==    Conduit

Тест 2 - На главной отображаются кнопки входа и регистрации
    [Documentation]
    ...    Preconditions: сайт Conduit запущен на localhost:4100,
    ...    пользователь не авторизован
    ...    Test Data: нет
    ...    Steps: открыть главную страницу, проверить навигацию
    ...    Expected Result: в шапке сайта видны кнопки Sign in и Sign up

    # Открываем главную страницу
    New Page    ${BASE_URL}

    # Проверяем, что кнопки навигации видны
    Wait For Elements State    text=Sign in    visible    timeout=${TIMEOUT}
    Get Element                text=Sign in
    Get Element                text=Sign up
