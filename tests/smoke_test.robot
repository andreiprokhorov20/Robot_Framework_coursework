*** Settings ***
Resource    ../resources/common.robot

Suite Setup       New Browser    ${BROWSER}    headless=False
Suite Teardown    Close Browser

*** Test Cases ***

Тест 1 - Главная страница открывается
    [Documentation]    Проверяем, что сайт доступен и заголовок правильный
    New Page           ${BASE_URL}
    Wait For Elements State
    ...    css=.navbar-brand
    ...    visible
    ...    timeout=${TIMEOUT}
    Get Title          ==    Conduit

Тест 2 - На главной есть кнопки входа и регистрации
    [Documentation]    Проверяем, что навигация отображается корректно
    New Page           ${BASE_URL}
    Wait For Elements State
    ...    text=Sign in
    ...    visible
    ...    timeout=${TIMEOUT}
    Get Element        text=Sign in
    Get Element        text=Sign up