@echo off
setlocal

REM このバッチは仮想環境の作成・依存関係のインストール・PYTHONPATHの設定・
REM Streamlitアプリの起動を自動で行います。

REM --- 設定 ---
set "VENV_DIR=.venv"
set "PYTHON_EXE=%VENV_DIR%\Scripts\python.exe"
set "REQUIREMENTS_FILE=requirements.txt"

REM --- メイン処理 ---
echo AIOCRアプリケーションのセットアップと起動を開始します...

REM 仮想環境が存在しない場合は作成する
if not exist "%VENV_DIR%\Scripts\activate" (
    echo.
    echo 仮想環境が見つかりません。新しい仮想環境を作成します: %VENV_DIR%
    python -m venv "%VENV_DIR%"
    if %errorlevel% neq 0 (
        echo 仮想環境の作成に失敗しました。Pythonがインストールされ、パスが通っているか確認してください。
        pause
        exit /b 1
    )
)

echo.
echo 仮想環境を有効化します。
call "%VENV_DIR%\Scripts\activate"

echo.
echo 必要なライブラリをインストールします...
"%PYTHON_EXE%" -m pip install -r "%REQUIREMENTS_FILE%"
if %errorlevel% neq 0 (
    echo ライブラリのインストールに失敗しました。
    pause
    exit /b 1
)

echo.
echo セットアップが完了しました。Streamlitアプリケーションを起動します。
echo ブラウザでアプリケーションが開きます。終了するにはこのウィンドウを閉じてください。

REM srcディレクトリをPYTHONPATHに追加
set "PYTHONPATH=%CD%\src;%PYTHONPATH%"

REM Streamlitアプリを起動
"%PYTHON_EXE%" -m streamlit run src/app/main.py

endlocal
