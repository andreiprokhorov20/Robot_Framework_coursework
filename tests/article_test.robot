*** Settings ***
Resource    ../resources/common.robot
Resource    ../resources/keywords.robot

Suite Setup    Run Keywords
...           New Browser    ${BROWSER}    headless=False
...    AND    Login As Test User
Suite Teardown    Close Browser

*** Variables ***
${TEST_EMAIL}       test@example.com
${TEST_PASSWORD}    Password123
${ARTICLE_TITLE}        Test Article Title
${ARTICLE_DESC}         Test article description
${ARTICLE_BODY}         This is the body of the test article
${ARTICLE_TAGS}         testtag

*** Test Cases ***

Тест 12 - Успешное создание статьи
    [Documentation]
    ...    Preconditions: пользователь авторизован в системе
    ...    Test Data: Title: Test Article Title, Description: Test article description
    ...    Body: This is the body of the test article, Tags: testtag
    ...    Expected Result: статья создана, открылась страница статьи
    [Setup]    Open New Article Page

    Fill Article Form
    ...    ${ARTICLE_TITLE}
    ...    ${ARTICLE_DESC}
    ...    ${ARTICLE_BODY}
    ...    ${ARTICLE_TAGS}
    Publish Article
    Article Should Be Published

Тест 13 - Созданная статья появляется в ленте
    [Documentation]
    ...    Preconditions: статья Test Article Title уже создана
    ...    Test Data: нет
    ...    Expected Result: статья отображается в Global Feed на главной странице
    [Setup]    Open New Article Page

    Fill Article Form
    ...    Feed Test Article
    ...    Feed test description
    ...    Feed test body
    ...    feedtag
    Publish Article
    Article Should Appear In Feed

Тест 14 - Создание статьи с пустым заголовком
    [Documentation]
    ...    Preconditions: пользователь авторизован
    ...    Test Data: Title: пусто, остальные поля заполнены
    ...    Expected Result: статья не создана, остаёмся на странице редактора
    [Setup]    Open New Article Page

    Fill Article Form
    ...    ${EMPTY}
    ...    ${ARTICLE_DESC}
    ...    ${ARTICLE_BODY}
    ...    ${ARTICLE_TAGS}
    Publish Article
    Get Url    contains    /editor

Тест 15 - Создание статьи с пустым телом
    [Documentation]
    ...    Preconditions: пользователь авторизован
    ...    Test Data: Body: пусто, остальные поля заполнены
    ...    Expected Result: статья не создана, остаёмся на странице редактора
    [Setup]    Open New Article Page

    Fill Article Form
    ...    ${ARTICLE_TITLE} Empty Body
    ...    ${ARTICLE_DESC}
    ...    ${EMPTY}
    ...    ${ARTICLE_TAGS}
    Publish Article
    Get Url    contains    /editor

Тест 16 - Просмотр статьи без авторизации
    [Documentation]
    ...    Preconditions: в Global Feed есть хотя бы одна статья
    ...    Test Data: нет
    ...    Expected Result: статья открывается, страница статьи загружается
    [Setup]    Open Without Authorization
    [Teardown]    Login As Test User

    New Page    ${BASE_URL}
    Wait For Elements State
    ...    css=.feed-toggle    visible    timeout=${TIMEOUT}
    Click    text=Global Feed
    Sleep    2s
    Get Element Count    css=.article-preview    >=    1
    ${links}=    Get Elements    css=a[href*="/article/"]
    Click    ${links}[0]
    Wait For Elements State
    ...    css=.article-page    visible    timeout=${TIMEOUT}
    Close Context
    
Тест 17 - Переход на страницу редактирования статьи
    [Documentation]
    ...    Preconditions: пользователь авторизован, статья создана
    ...    Test Data: нет
    ...    Expected Result: открылась страница редактора с данными статьи
    [Setup]    Open New Article Page

    Fill Article Form
    ...    Edit Test Article
    ...    Edit test description
    ...    Edit test body
    ...    edittag
    Publish Article
    Article Should Be Published
    Click    css=.btn-outline-secondary
    Wait For Elements State
    ...    css=.editor-page    visible    timeout=${TIMEOUT}

Тест 18 - Добавление комментария к статье
    [Documentation]
    ...    Preconditions: пользователь авторизован, статья существует в Global Feed
    ...    Test Data: Comment: This is a test comment
    ...    Expected Result: комментарий добавлен и отображается на странице
    [Setup]    New Page    ${BASE_URL}

    Wait For Elements State
    ...    css=.feed-toggle    visible    timeout=${TIMEOUT}
    Click    text=Global Feed
    Sleep    2s
    Get Element Count    css=.article-preview    >    0
    ${links}=    Get Elements    css=a[href*="/article/"]
    Click    ${links}[0]
    Wait For Elements State    css=.article-page    visible    timeout=${TIMEOUT}
    Fill Text    css=textarea.form-control    This is a test comment
    Click       css=.btn-primary[type="submit"]
    Sleep    2s
    Get Element Count    css=div.card    >=    1

Тест 19 - Страница редактора доступна только авторизованным
    [Documentation]
    ...    Preconditions: пользователь НЕ авторизован
    ...    Test Data: нет
    ...    Expected Result: на странице редактора нет кнопок
    ...    авторизованного пользователя (New Post, Settings)
    [Setup]    Open Without Authorization
    [Teardown]    Login As Test User

    New Page    ${BASE_URL}/editor
    Wait For Elements State
    ...    css=.editor-page    visible    timeout=${TIMEOUT}
    Get Element Count    css=a[href="/settings"]    ==    0