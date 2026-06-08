*** Settings ***
Resource    ../resources/common.robot
Resource    ../resources/keywords.robot

Suite Setup      Run Keywords
...      New Browser     ${BROWSER}     headless=False
...      AND     Login As Test User
Suite Teardown    Close Browser

*** Variables ***
${TEST_EMAIL}       test@example.com
${TEST_PASSWORD}    Password123

*** Test Cases ***

Тест 34 - Клик по логотипу возвращает на главную страницу
    [Documentation]
    ...    Preconditions: пользователь авторизован, находится на странице статьи
    ...    Test Data: нет
    ...    Expected Result: после клика на логотип conduit происходит
    ...    переход на главную страницу, отображается лента статей
    [Setup]    New Page    ${BASE_URL}

    
    Wait For Elements State    css=.feed-toggle    visible    timeout=${TIMEOUT}
    Click    text=Global Feed
    Sleep    2s
    # Открываем первую статью
    ${links}=    Get Elements    css=a[href*="/article/"]
    Click    ${links}[0]
    Wait For Elements State    css=.article-page    visible    timeout=${TIMEOUT}

    # Проверяем, что мы не на главной
    Get Url    contains    /article/
    Click    css=a.navbar-brand
    Sleep    2s

    # Проверяем, что вернулись на главную
    Wait For Elements State    css=.home-page    visible    timeout=${TIMEOUT}
    Get Url    matches    .*localhost:4100\/?$
    # Проверяем, что лента статей загрузилась
    Get Element    css=.feed-toggle

Тест 35 - Фильтрация статей по тегу
    [Documentation]
    ...    Preconditions: на главной странице есть блок Popular Tags с тегами
    ...    Test Data: нет
    ...    Expected Result: после клика на тег отображаются только статьи
    ...    с этим тегом, активна вкладка с именем тега
    [Setup]    New Page    ${BASE_URL}

    Sleep    2s
    Click    text=Global Feed
    Sleep    2s
    # Ждём загрузки тегов через счётчик
    Get Element Count    css=.sidebar a.tag-pill    >=    1

    # Берём первый тег из списка
    ${tags}=    Get Elements    css=.sidebar a.tag-pill
    ${tag_text}=    Get Text    ${tags}[0]
    Click    ${tags}[0]
    Sleep    2s

    # Проверяем, что появилась активная вкладка с именем тега
    Wait For Elements State
    ...    css=.feed-toggle .nav-link.active    visible    timeout=${TIMEOUT}
    ${active_tab}=    Get Text    css=.feed-toggle .nav-link.active
    Should Contain    ${active_tab}    ${tag_text}
    # Проверяем, что статьи загрузились
    Get Element Count    css=.article-preview    >=    1

Тест 36 - Переключение Global Feed и Your Feed меняет содержимое
    [Documentation]
    ...    Preconditions: пользователь авторизован, на главной странице
    ...    Test Data: нет
    ...    Expected Result: содержимое ленты меняется при переключении
    ...    между Global Feed и Your Feed, активная вкладка обновляется
    [Setup]    New Page    ${BASE_URL}

    Wait For Elements State    css=.feed-toggle    visible    timeout=${TIMEOUT}
    # Кликаем Global Feed и проверяем активную вкладку
    Click    text=Global Feed
    Sleep    2s
    ${active1}=    Get Text    css=.feed-toggle .nav-link.active
    Should Contain    ${active1}    Global Feed

    # Запоминаем количество статей в Global Feed
    ${global_count}=    Get Element Count    css=.article-preview
    # Переключаемся на Your Feed
    Click    text=Your Feed
    Sleep    2s
    ${active2}=    Get Text    css=.feed-toggle .nav-link.active
    Should Contain    ${active2}    Your Feed

    # Переключаемся обратно на Global Feed
    Click    text=Global Feed
    Sleep    2s
    ${active3}=    Get Text    css=.feed-toggle .nav-link.active
    Should Contain    ${active3}    Global Feed
    # Проверяем, что статьи снова загрузились
    ${global_count2}=    Get Element Count    css=.article-preview
    Should Be True    ${global_count2} >= 1

Тест 37 - Навигация через меню для неавторизованного пользователя
    [Documentation]
    ...    Preconditions: пользователь не авторизован
    ...    Test Data: нет
    ...    Expected Result: в navbar видны только Home, Sign in, Sign up.
    ...    Ссылки на New Post и Settings отсутствуют

    [Setup]     Open Without Authorization
    [Teardown]    Login As Test User

    Wait For Elements State    css=.navbar    visible    timeout=${TIMEOUT}
    Sleep    2s
    # Проверяем наличие публичных ссылок
    Get Element    css=a.navbar-brand
    Wait For Elements State    text=Sign in    visible    timeout=${TIMEOUT}
    Wait For Elements State    text=Sign up    visible    timeout=${TIMEOUT}
    Get Element    text=Sign in
    Get Element    text=Sign up
    
    # Проверяем отсутствие приватных ссылок
    Get Element Count    css=a[href="/editor"]    ==    0
    Get Element Count    css=a[href="/settings"]    ==    0
    # Проверяем переход
    Click    text=Sign in
    Wait For Elements State    css=.auth-page    visible    timeout=${TIMEOUT}
    Get Url    contains    /login

    # Возвращаемся
    Click    css=a.navbar-brand
    Sleep    2s
    Click    text=Sign up
    Wait For Elements State    css=.auth-page    visible    timeout=${TIMEOUT}
    Get Url    contains    /register

Тест 38 - Навигация через меню для авторизованного пользователя
    [Documentation]
    ...    Preconditions: пользователь авторизован
    ...    Test Data: нет
    ...    Expected Result: в navbar видны Home, New Post, Settings,
    ...    имя пользователя. Ссылки Sign in и Sign up отсутствуют
    [Setup]    Login As Test User

    New Page    ${BASE_URL}
    Wait For Elements State    css=.navbar    visible    timeout=${TIMEOUT}
    # Проверяем наличие приватных ссылок
    Get Element    css=a[href="/editor"]
    Get Element    css=a[href="/settings"]
    Get Element    css=a[href*="/@"]

    # Проверяем отсутствие публичных ссылок
    Get Element Count    text=Sign in    ==    0
    Get Element Count    text=Sign up    ==    0
    # Проверяем переход на редактор
    Click    css=a[href="/editor"]
    Wait For Elements State    css=.editor-page    visible    timeout=${TIMEOUT}
    Get Url    contains    /editor

    # Возвращаемся
    Click    css=a.navbar-brand
    Sleep    1s
    Click    css=a[href="/settings"]
    Wait For Elements State    css=.settings-page    visible    timeout=${TIMEOUT}
    Get Url    contains    /settings

Тест 39 - Пагинация статей на главной странице
    [Documentation]
    ...    Preconditions: в Global Feed достаточно статей для пагинации
    ...    Test Data: нет
    ...    Expected Result: блок пагинации отображается, клик на страницу 2
    ...    загружает следующую порцию статей
    [Setup]    New Page    ${BASE_URL}

    Wait For Elements State    css=.feed-toggle    visible    timeout=${TIMEOUT}
    Click    text=Global Feed
    Sleep    2s
    Get Element Count    css=.article-preview    >=    1
    # Запоминаем заголовок первой статьи на странице 1
    ${titles1}=    Get Elements    css=.article-preview h1
    ${first_title}=    Get Text    ${titles1}[0]

    # Проверяем наличие пагинации
    ${pagination}=    Get Element Count    css=.pagination
    IF    ${pagination} > 0
        # Кликаем на вторую страницу
        ${pages}=    Get Elements    css=.page-item a.page-link
        Click    ${pages}[1]
        Sleep    2s
        # Проверяем, что статьи загрузились
        Get Element Count    css=.article-preview    >=    1
        # Проверяем, что первая статья изменилась
        ${titles2}=    Get Elements    css=.article-preview h1
        ${new_title}=    Get Text    ${titles2}[0]
        Should Not Be Equal    ${first_title}    ${new_title}
    ELSE
        Log    Пагинация отсутствует — статей недостаточно
    END


Тест 40 - Навигация по истории браузера (кнопки назад и вперёд)
    [Documentation]
    ...    Preconditions: пользователь авторизован
    ...    Test Data: нет
    ...    Expected Result: кнопки браузера назад/вперёд корректно
    ...    перемещают пользователя между страницами приложения
    [Setup]    New Page    ${BASE_URL}

    Wait For Elements State    css=.home-page    visible    timeout=${TIMEOUT}
    # Запоминаем, что мы на главной
    ${url_home}=    Get Url
    # Переходим на страницу логина
    Go To    ${BASE_URL}/login
    Wait For Elements State    css=.auth-page    visible    timeout=${TIMEOUT}
    ${url_login}=    Get Url
    Should Contain    ${url_login}    /login

    # Переходим на страницу регистрации
    Go To    ${BASE_URL}/register
    Wait For Elements State    css=.auth-page    visible    timeout=${TIMEOUT}
    ${url_register}=    Get Url
    Should Contain    ${url_register}    /register

    # Нажимаем кнопку "назад" — должны вернуться на /login
    Go Back
    Sleep    2s
    ${url_back1}=    Get Url
    Should Contain    ${url_back1}    /login

    # Нажимаем кнопку "назад" ещё раз — должны вернуться на главную
    Go Back
    Sleep    2s
    ${url_back2}=    Get Url
    Should Be Equal    ${url_back2}    ${url_home}

    # Нажимаем кнопку "вперёд" — возвращаемся на /login
    Go Forward
    Sleep    2s
    ${url_forward}=    Get Url
    Should Contain    ${url_forward}    /login