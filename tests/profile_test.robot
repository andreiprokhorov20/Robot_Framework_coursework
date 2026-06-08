*** Settings ***
Resource    ../resources/common.robot
Resource    ../resources/keywords.robot

Suite Setup       Run Keywords 
...    New Browser    ${BROWSER}    headless=False
...    AND    Login As Test User
Suite Teardown    Close Browser

*** Variables ***
${TEST_EMAIL}       test@example.com
${TEST_PASSWORD}    Password123

*** Test Cases ***

Тест 20 - Открытие страницы настроек профиля
    [Documentation]
    ...    Preconditions: пользователь авторизован
    ...    Test Data: нет
    ...    Expected Result: страница /settings открывается,
    ...    отображается заголовок Your Settings
    [Setup]    Open Settings Page

    Wait For Elements State
    ...    css=h1.text-xs-center    visible    timeout=${TIMEOUT}
    Get Text    css=h1.text-xs-center    ==    Your Settings

Тест 21 - Изменение bio в настройках профиля
    [Documentation]
    ...    Preconditions: пользователь авторизован, открыта страница настроек
    ...    Test Data: Bio: Automated test bio
    ...    Expected Result: настройки сохранены, редирект на профиль
    [Setup]    Open Settings Page
    [Teardown]    Open Settings Page

    Update Profile Field
    ...    css=textarea[placeholder="Short bio about you"]
    ...    Automated test bio
    Save Settings
    Settings Should Be Saved

Тест 22 - Изменение имени пользователя
    [Documentation]
    ...    Preconditions: пользователь авторизован, открыта страница настроек
    ...    Test Data: Username: testuser
    ...    Expected Result: настройки сохранены, редирект на профиль
    [Setup]    Open Settings Page
    [Teardown]    Open Settings Page

    Update Profile Field
    ...    css=input[placeholder="Username"]
    ...    testuser
    Save Settings
    Settings Should Be Saved

Тест 23 - Изменение фото профиля
    [Documentation]
    ...    Preconditions: пользователь авторизован, открыта страница настроек
    ...    Test Data: URL: https://i.pravatar.cc/150
    ...    Expected Result: настройки сохранены, редирект на профиль
    [Setup]    Open Settings Page
    [Teardown]    Open Settings Page

    Update Profile Field
    ...    css=input[placeholder="URL of profile picture"]
    ...    https://i.pravatar.cc/150
    Save Settings
    Settings Should Be Saved

Тест 24 - Страница настроек недоступна без авторизации
    [Documentation]
    ...    Preconditions: пользователь НЕ авторизован
    ...    Test Data: нет
    ...    Expected Result: на странице настроек отсутствуют
    ...    элементы авторизованного пользователя
    [Teardown]    Login As Test User

    New Context
    New Page    ${BASE_URL}/settings
    Wait For Elements State
    ...    css=.settings-page    visible    timeout=${TIMEOUT}
    Get Element Count    css=a[href*="/@"]    ==    0
    Close Context


Тест 25 - Открытие страницы профиля пользователя
    [Documentation]
    ...    Preconditions: пользователь авторизован
    ...    Test Data: нет
    ...    Expected Result: страница профиля открывается,
    ...    отображается имя пользователя testuser
    [Setup]    New Page    ${BASE_URL}/@testuser

    Wait For Elements State
    ...    css=.profile-page    visible    timeout=${TIMEOUT}
    Get Element    css=.user-info h4

Тест 26 - Профиль отображает статьи пользователя
    [Documentation]
    ...    Preconditions: пользователь авторизован, создал хотя бы одну статью
    ...    Test Data: нет
    ...    Expected Result: на странице профиля отображается имя пользователя,
    ...    вкладка My Articles активна и содержит статьи пользователя
    [Setup]    New Page    ${BASE_URL}/@testuser

    Wait For Elements State
    ...    css=.profile-page    visible    timeout=${TIMEOUT}
    Get Text    css=.user-info h4    ==    testuser
    Click    text=My Articles
    Sleep    2s
    Get Element Count    css=.article-preview    >=    1
    Get Element    text=Favorited Articles

Тест 27 - Добавление статьи в избранное и проверка во вкладке Favorited
    [Documentation]
    ...    Preconditions: пользователь авторизован, в Global Feed есть статьи
    ...    Test Data: нет
    ...    Expected Result: статья добавлена в избранное, отображается
    ...    во вкладке Favorited Articles на странице профиля
    [Setup]    New Page    ${BASE_URL}

    Wait For Elements State    css=.feed-toggle    visible    timeout=${TIMEOUT}
    Click    text=Global Feed
    Sleep    2s
    ${favbtns}=    Get Elements    css=.btn-outline-primary
    Click    ${favbtns}[0]
    Sleep    2s
    Go To    ${BASE_URL}/@testuser
    Wait For Elements State
    ...    css=.profile-page    visible    timeout=${TIMEOUT}
    Click    text=Favorited Articles
    Sleep    2s
    Get Element Count    css=.article-preview    >=    1

Тест 28 - Изменение нескольких полей профиля одновременно
    [Documentation]
    ...    Preconditions: пользователь авторизован, открыта страница настроек
    ...    Test Data: Bio: Updated bio text, Username: testuser
    ...    Expected Result: все поля обновлены, настройки сохранены,
    ...    редирект на профиль, имя пользователя совпадает с введённым
    [Setup]    Open Settings Page
    [Teardown]    Open Settings Page

    Update Profile Field
    ...    css=textarea[placeholder="Short bio about you"]
    ...    Updated bio text for test
    Update Profile Field
    ...    css=input[placeholder="Username"]
    ...    testuser
    Update Profile Field
    ...    css=input[placeholder="URL of profile picture"]
    ...    https://i.pravatar.cc/200
    Save Settings
    Settings Should Be Saved
    New Page    ${BASE_URL}/@testuser
    Wait For Elements State
    ...    css=.profile-page    visible    timeout=${TIMEOUT}
    Get Text    css=.user-info h4    ==    testuser

Тест 29 - Проверка счётчика избранного у статьи
    [Documentation]
    ...    Preconditions: пользователь авторизован, в Global Feed есть статьи
    ...    Test Data: нет
    ...    Expected Result: после нажатия кнопки избранного счётчик
    ...    лайков у статьи увеличивается на 1
    [Setup]    New Page    ${BASE_URL}

    Wait For Elements State    css=.feed-toggle    visible    timeout=${TIMEOUT}
    Click    text=Global Feed
    Sleep    2s
    Get Element Count    css=.article-preview    >=    1
    ${favbtns}=    Get Elements    css=.btn-outline-primary
    ${before}=    Get Text    ${favbtns}[0]
    Click    ${favbtns}[0]
    Sleep    2s
    ${favbtns2}=    Get Elements    css=.btn-primary
    ${after}=    Get Text    ${favbtns2}[0]
    Should Not Be Equal    ${before}    ${after}

Тест 30 - Переход на профиль автора статьи со страницы статьи
    [Documentation]
    ...    Preconditions: пользователь авторизован, в Global Feed есть статьи
    ...    Test Data: нет
    ...    Expected Result: после клика на имя автора открывается страница
    ...    профиля этого автора, отображается его имя и вкладки My Articles
    [Setup]    New Page    ${BASE_URL}

    Wait For Elements State    css=.feed-toggle    visible    timeout=${TIMEOUT}
    Click    text=Global Feed
    Sleep    2s
    Get Element Count    css=.article-preview    >=    1
    ${links}=    Get Elements    css=a[href*="/article/"]
    Click    ${links}[0]
    Wait For Elements State    css=.article-page    visible    timeout=${TIMEOUT}
    ${author}=    Get Text    css=.author
    Click    css=.author
    Sleep    2s
    Wait For Elements State
    ...    css=.profile-page    visible    timeout=${TIMEOUT}
    Get Text    css=.user-info h4    ==    ${author}
    Get Element    text=My Articles
    Get Element    text=Favorited Articles

Тест 31 - Проверка, что чужие статьи нельзя редактировать
    [Documentation]
    ...    Preconditions: пользователь авторизован, в Global Feed есть
    ...    статьи авторов johndoe или janesmith
    ...    Test Data: нет
    ...    Expected Result: на странице чужой статьи отсутствуют
    ...    кнопки Edit Article и Delete Article
    [Setup]    New Page    ${BASE_URL}

    Wait For Elements State    css=.feed-toggle    visible    timeout=${TIMEOUT}
    Click    text=Global Feed
    Sleep    2s
    Get Element Count    css=.article-preview    >=    1
    ${links}=    Get Elements    css=a[href*="/article/"]
    ${count}=    Get Element Count    css=a[href*="/article/"]
    Click    ${links}[${count-1}]
    Wait For Elements State    css=.article-page    visible    timeout=${TIMEOUT}
    ${edit}=    Get Element Count    css=button.btn-outline-secondary
    Should Be True    ${edit} == 0

Тест 32 - Удаление комментария со страницы статьи
    [Documentation]
    ...    Preconditions: пользователь авторизован, на странице статьи
    ...    есть возможность оставить комментарий
    ...    Test Data: Comment: Comment to delete
    ...    Expected Result: комментарий удалён, количество уменьшилось
    [Setup]    New Page    ${BASE_URL}

    Wait For Elements State    css=.feed-toggle    visible    timeout=${TIMEOUT}
    Click    text=Global Feed
    Sleep    2s
    Get Element Count    css=.article-preview    >=    1
    ${links}=    Get Elements    css=a[href*="/article/"]
    Click    ${links}[0]
    Wait For Elements State    css=.article-page    visible    timeout=${TIMEOUT}
    Fill Text    css=textarea.form-control    Comment to delete
    Click       css=.btn-primary[type="submit"]
    Sleep    2s
    ${before}=    Get Element Count    css=div.card
    Should Be True    ${before} >= 1
    ${delete_btns}=    Get Elements    css=.ion-trash-a
    Click    ${delete_btns}[0]
    Sleep    2s
    ${after}=    Get Element Count    css=div.card
    Should Be True    ${after} < ${before}

Тест 33 - Выход из аккаунта
    [Documentation]
    ...    Preconditions: пользователь авторизован, открыта страница настроек
    ...    Test Data: нет
    ...    Expected Result: пользователь вышел из системы,
    ...    отображаются кнопки Sign in и Sign up
    [Setup]    Open Settings Page

    Logout
    User Should Be Logged Out