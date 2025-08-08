### **To: コーディングAI**

**件名:** AIOCRプロジェクトのエラー修正と、堅牢な実行環境への移行に関する開発指示

#### **1\. 現状の課題分析**

ユーザーから提供されたエラーログ  
＃＃＃＃  
────────────────────────── Traceback (most recent call last) ───────────────────────────

  C:\\Users\\横山裕明\\AppData\\Local\\Programs\\Python\\Python311\\Lib\\site-packages\\streamli

  t\\runtime\\scriptrunner\\exec\_code.py:128 in exec\_func\_with\_error\_handling

  C:\\Users\\横山裕明\\AppData\\Local\\Programs\\Python\\Python311\\Lib\\site-packages\\streamli

  t\\runtime\\scriptrunner\\script\_runner.py:667 in code\_to\_exec

  C:\\Users\\横山裕明\\AppData\\Local\\Programs\\Python\\Python311\\Lib\\site-packages\\streamli

  t\\runtime\\scriptrunner\\script\_runner.py:165 in \_mpa\_v1

  C:\\Users\\横山裕明\\AppData\\Local\\Programs\\Python\\Python311\\Lib\\site-packages\\streamli

  t\\navigation\\page.py:300 in run

  C:\\Users\\横山裕明\\Downloads\\AIOCR-main

  (2)\\AIOCR-main\\src\\app\\pages\\0\_Template\_Editor.py:228 in \<module\>

    225

    226

    227 if \_\_name\_\_ \== "\_\_main\_\_":

  ❱ 228 │   main()

    229

＃＃＃＃＃

を分析した結果、streamlit-drawable-canvasライブラリに関連する問題が根本原因であると特定した。

* **エラー発生箇所:** src/app/pages/0\_Template\_Editor.py 内の st\_canvas 関数の呼び出し。  
* **直接的な原因:** 現在のPython環境にインストールされている streamlit-drawable-canvas のバージョンが、streamlit 本体やプロジェクトのコードと互換性がない。  
* **潜在的な問題:** プロジェクトが poetry を使用しているが、ユーザーが仮想環境の概念や操作に不慣れなため、意図しないグローバル環境へのインストールや、依存関係の不整合が発生しやすい状況にある。poetry.lockファイルは存在するものの、それが実際の実行環境に正しく反映されていない可能性が高い。

#### **2\. 解決策の基本方針**

現在の複雑な依存関係の問題を根本的に解決し、誰でも簡単かつ確実にアプリケーションを実行できる環境を構築するため、以下の通りアプローチを全面的に見直す。

1. **依存関係管理ツールの変更:**  
   * **現状:** poetry  
   * **変更後:** Python標準の仮想環境管理ツール **venv** と、パッケージ管理ツール **pip** に移行する。これにより、特別なツールのインストールが不要になり、Python開発者にとって最も一般的な手法で環境を管理できる。  
2. **実行プロセスの自動化:**  
   * ユーザーが仮想環境の有効化（activate）などを意識する必要がないように、環境構築からアプリケーション起動までをワンストップで実行する **バッチファイル (.bat)** を提供する。  
3. **ドキュメントの刷新:**  
   * プロジェクトの目的、エラーの原因、そして新しい環境構築手順を詳細に記載した **README.md** を全面的に書き換える。これにより、ユーザーはプロジェクトの全体像と具体的な操作手順を正確に理解できる。

#### **3\. 具体的な実装タスク**

以下の手順に従い、プロジェクトファイルを修正・作成せよ。

##### **タスク 3.1: 依存関係定義ファイル requirements.txt の作成**

pyproject.toml を参照し、以下の内容でプロジェクトルートに requirements.txt を新規作成する。バージョンを固定することで、環境による動作差異をなくす。

\# requirements.txt  
streamlit\>=1.23.1,\<1.41  
pandas\>=2.0.3,\<3.0.0  
pydantic\>=2.0.3,\<3.0.0  
opencv-python\>=4.8.0,\<5.0.0  
python-dotenv\>=1.0.0,\<2.0.0  
PyYAML\>=6.0,\<7.0  
pydantic-settings\>=2.10.1,\<3.0.0  
openai\>=1.98.0,\<2.0.0  
aiohttp\>=3.9.5,\<4.0.0  
streamlit-drawable-canvas-fix==0.9.7  
gitpython\<3.1.19  
altair\<6  
pyarrow\<21.0.0

**【重要】** gitpython, altair, pyarrow のバージョンに上限を追加した。これは、streamlit のバージョンとの互換性を保ち、将来的な依存関係エラーを未然に防ぐためである。

##### **タスク 3.2: 自動実行バッチファイル setup\_and\_run.bat の作成**

ユーザーがダブルクリックするだけで全てが完了するように、以下の内容で setup\_and\_run.bat を新規作成する。

@echo off  
setlocal

REM \--- 設定 \---  
set VENV\_DIR=.venv  
set PYTHON\_EXE=%VENV\_DIR%\\Scripts\\python.exe  
set REQUIREMENTS\_FILE=requirements.txt

REM \--- メイン処理 \---  
echo AIOCRアプリケーションのセットアップと起動を開始します...

REM 仮想環境が存在しない場合は作成する  
if not exist "%VENV\_DIR%\\Scripts\\activate" (  
    echo.  
    echo 仮想環境が見つかりません。新しい仮想環境を作成します: %VENV\_DIR%  
    python \-m venv %VENV\_DIR%  
    if %errorlevel% neq 0 (  
        echo 仮想環境の作成に失敗しました。Pythonがインストールされ、パスが通っているか確認してください。  
        pause  
        exit /b 1  
    )  
)

echo.  
echo 仮想環境を有効化します。  
call "%VENV\_DIR%\\Scripts\\activate"

echo.  
echo 必要なライブラリをインストールまたは更新します...  
"%PYTHON\_EXE%" \-m pip install \-r "%REQUIREMENTS\_FILE%"  
if %errorlevel% neq 0 (  
    echo ライブラリのインストールに失敗しました。  
    pause  
    exit /b 1  
)

echo.  
echo セットアップが完了しました。Streamlitアプリケーションを起動します。  
echo ブラウザでアプリケーションが開きます。終了するにはこのウィンドウを閉じてください。

REM srcディレクトリをPYTHONPATHに追加  
set "PYTHONPATH=%CD%\\src;%PYTHONPATH%"

REM Streamlitアプリを起動  
"%PYTHON\_EXE%" \-m streamlit run src/app/main.py

endlocal

##### **タスク 3.3: README.md の全面的な刷新**

既存の README.md を下記の内容で完全に置き換える。エラーの背景から具体的な手順までを網羅的に解説する。

\# AIOCR: AIによる高精度OCRアプリケーション

このプロジェクトは、手書き帳票などの画像からテキストを抽出し、データ入力を自動化・支援するためのAI-OCRツールです。Streamlitを使用して構築されており、直感的なUIで操作できます。

\#\# 1\. 発生していた問題と解決策

\#\#\# 問題の原因

以前のバージョンでは、\`Template Editor\`ページでROI（読み取り範囲）を指定する際にエラーが発生していました。これは、プロジェクトが使用している\`streamlit\`と、描画ライブラリである\`streamlit-drawable-canvas\`の間にバージョンの互換性がなかったことが原因です。

また、\`Poetry\`というツールで依存関係を管理していましたが、環境構築が複雑になりがちで、ユーザーの環境で意図せず古いバージョンのライブラリが使われてしまう問題がありました。

\#\#\# 解決策

この問題を根本的に解決し、誰でも簡単に安定した環境を構築できるように、以下の改善を行いました。

1\.  \*\*Python標準の仮想環境(\`venv\`)を利用:\*\* プロジェクトごとに独立したPython環境を用意することで、他のプログラムとの依存関係の衝突を防ぎます。  
2\.  \*\*\`pip\`と\`requirements.txt\`によるシンプルなパッケージ管理:\*\* 必要なライブラリとそのバージョンを\`requirements.txt\`に明記し、\`pip\`コマンドで一括インストールできるようにしました。  
3\.  \*\*セットアップと実行の完全自動化:\*\* \`setup\_and\_run.bat\`というバッチファイルをダブルクリックするだけで、仮想環境の構築からライブラリのインストール、アプリケーションの起動までが自動的に行われるようにしました。

\---

\#\# 2\. 簡単実行ガイド（推奨）

専門的な知識は不要です。以下の手順でアプリケーションを起動できます。

1\.  プロジェクトファイルをダウンロードして、任意の場所に展開します。  
2\.  \`setup\_and\_run.bat\` ファイルを探し、ダブルクリックして実行します。  
3\.  初回実行時は、コマンドプロンプトの画面が開き、仮想環境の構築と必要なライブラリのインストールが自動的に始まります。（少し時間がかかります）  
4\.  セットアップが完了すると、自動的にブラウザが立ち上がり、AIOCRアプリケーションが表示されます。

次回以降は、\`setup\_and\_run.bat\` を実行すればすぐにアプリケーションが起動します。

\---

\#\# 3\. 手動での環境構築ガイド

開発やカスタマイズを行いたい方向けに、手動でのセットアップ手順を記載します。

\#\#\# ステップ 1: 仮想環境の作成と有効化

まず、プロジェクトのルートディレクトリでコマンドプロンプトを開き、以下のコマンドを実行して\`.venv\`という名前の仮想環境を作成します。

\`\`\`bash  
python \-m venv .venv

次に、作成した仮想環境を有効化（アクティベート）します。

.venv\\Scripts\\activate

コマンドプロンプトの行頭に (.venv) と表示されれば、仮想環境が有効になっています。

### **ステップ 2: 依存ライブラリのインストール**

以下のコマンドを実行し、requirements.txt に記載されたライブラリをインストールします。

pip install \-r requirements.txt

### **ステップ 3: アプリケーションの実行**

以下のコマンドでStreamlitアプリケーションを起動します。

streamlit run src/app/main.py

## **4\. 使い方**

1. **テンプレートの作成:**  
   * サイドバーから Template Editor を選択します。  
   * 基準となる帳票の画像をアップロードします。  
   * 画像の上でマウスをドラッグして、読み取りたい領域（ROI）を四角形で囲みます。  
   * 各ROIに名前や検証ルール（例: regex:^\\d{7}$ で郵便番号を検証）を設定します。  
   * テンプレート名を入力して「保存」します。  
2. **OCRの実行:**  
   * サイドバーから Main OCR を選択します。  
   * 処理したい画像（複数可）をアップロードします。  
   * 先ほど作成したテンプレートを選択します。  
   * 「OCR処理実行」ボタンを押すと、処理が開始されます。  
3. **結果のレビュー:**  
   * サイドバーから Review を選択します。  
   * AIが読み取りに自信がない、または検証ルールに違反した項目が一覧表示されます。  
   * 画像を確認しながら、正しいテキストに修正し、結果を確定できます。

\#\#\#\#\# \*\*タスク 3.4: 不要なファイルのクリーンアップ\*\*

混乱を避けるため、以下の古い設定ファイルをプロジェクトから \*\*削除\*\* すること。

\* \`pyproject.toml\`  
\* \`poetry.lock\`  
\* \`run.bat\` (新しい \`setup\_and\_run.bat\` に役割を移譲)

\---  
\*\*指示は以上です。これらのタスクを正確に実行してください。\*\*  
