# TeXBridge

[TOC]

## 1. このリポジトリでできること

TeXBridge は、日本語と英語を含む LaTeX 原稿から、**文書全体と章ごとの PDF** を作成するテンプレートです。

- ローカルの TeX Live または Docker コンテナーで、原稿を編集・ビルドできます。章ごとのビルドも可能です。
- GitHub Actions で、クラウド上で定期的に PDF を生成できます。
- 全体版を Dropbox 経由で共有できます。

## 2. 環境構築手順

Git の操作と TeX のビルドは**ターミナル**で行います。コマンド例は Bash を想定しています。VS Code で編集・ビルドする場合は、2.1 の接続を済ませてから 2.5 を参照してください。

### 2.1. Git でクローンして自分のリポジトリに接続する

ここでは、配布元の [D-Morita-Phys/TeXBridge](https://github.com/D-Morita-Phys/TexBridge) をクローンし、原稿の変更を自分の GitHub リポジトリに保存します。事前に [Git](https://git-scm.com/downloads) をインストールしてください。

#### 2.1.1. GitHub で自分用の空のリポジトリを作成する

GitHub にサインインし、画面右上の **＋ → New repository** から [Create a new repository](https://github.com/new) を開きます。ここでは `my-thesis` という名前で作成します。

| 画面の項目 | 入力・選択する内容 |
| --- | --- |
| **Owner** | 自分の GitHub アカウント |
| **Repository name** | `my-thesis`（任意の名前に変更可） |
| **Description** | 任意。空欄でも構いません |
| **Choose visibility** | 未公開の原稿を扱う場合は **Private** |
| **Add README** | **Off** |
| **Add .gitignore** | **No .gitignore** |
| **Add license** | **No license** |

画面下の **Create repository** をクリックします。作成後の **Quick setup** で **HTTPS** を選び、URL 右側のコピーアイコンをクリックします。この URL は 2.1.3 で使います。空のリポジトリには、配布元のファイルとコミット履歴をそのまま送れます。

#### 2.1.2. TeXBridge をクローンする

ターミナルで自分が保存したいディレクトリに移動し、配布元をクローンします。

```bash
git clone https://github.com/D-Morita-Phys/TexBridge.git
cd TeXBridge
```

#### 2.1.3. 自分のリポジトリに接続して初回のプッシュを行う

クローン直後の `origin` は配布元を指しています。同じターミナルで配布元の名前を `upstream` に変更し、自分のリポジトリを `origin` に登録します。2 行目の URL 全体を 2.1.1 でコピーした URL に置き換えてください。

```bash
git remote rename origin upstream
git remote add origin https://github.com/YOUR-ACCOUNT/my-thesis.git
git remote -v
```

`git remote -v` の出力で、`origin` の `(push)` が自分の URL、`upstream` が配布元の URL になっていることを確認し、`main` ブランチを送ります。

```bash
git push -u origin main
```

GitHub で自分のリポジトリの **Code** タブを再読み込みし、`main` に `README.md` や `latex/` が表示されたら接続完了です。以降のコマンドは、`README.md` と `scripts/` があるリポジトリのルートで実行します。

### 2.2. セットアップ

次のどちらか一方を選びます。どちらも [latex/.latexmkrc](latex/.latexmkrc) の設定で upLaTeX、upBibTeX、dvipdfmx を使います。修士論文のテンプレートに指定がある場合は、指定された TeX エンジンを確認してください。　基本はupLaTex ですべて実行できると思います。

#### 2.2.1. ローカルの TeX を使う場合

日本語組版に対応した TeX Live、latexmk、Bash をインストールします。TeX Live のパッケージを個別に選ぶ場合は、[プリアンブル](latex/preamble.tex) にある `subfiles`、`pxjahyper` なども含めます。次のコマンドで各ツールのパスを確認します。

```bash
command -v uplatex upbibtex dvipdfmx latexmk bash
```

#### 2.2.2. (任意) Docker コンテナーを使う場合

自分のローカルに tex を入れたくない場合は、Docker 上での編集も可能です。  
Docer Compose が使える環境（Docker Desktop など）を用意します。インストール方法はここでは説明しません。  
インストール後、Docker を起動し、リポジトリのルートから次のコマンドでコンテナー内の Bash を開きます。初回は TeX Live のイメージを取得します。

```bash
docker compose version
docker compose -f .devcontainer/compose.yaml run --rm --workdir /workspaces/TeXBridge thesis bash
```

コンテナー内で `pwd` が `/workspaces/TeXBridge` を示すことを確認し、そのまま 2.3 のコマンドを実行します。作業後は `exit` でホスト側に戻ります。コンテナーは終了時に削除されますが、原稿と生成した PDF はホスト側に残ります。Git の操作はホスト側で行います。

このあとの手順におけるターミナル操作も、すべて Docker 上で可能です。

追加のディレクトリをマウントする場合は、起動前に `.devcontainer/.env` に `THESIS_MOUNTS_FILE=personal/mounts.yaml` を記載し、`.devcontainer/personal/mounts.yaml` の `services.local.volumes` にマウントを定義します。

### 2.3. TeX の編集

まずサンプルの全体版と章別版をビルドします。

```bash
bash scripts/build_thesis.sh
bash scripts/build_chapters.sh
```

`build/pdf/thesis.pdf`（全体版）と `build/pdf/chapters/Sample.pdf`（章別版）を開いて組版を確認します。原稿を任意のエディターで編集・保存したら、上記のスクリプトを再実行して PDF を更新します。

| 編集する内容 | ファイル |
| --- | --- |
| 章の掲載順・目次・文献一覧 | [latex/main.tex](latex/main.tex) |
| 題目・著者 | [latex/authorInfo.tex](latex/authorInfo.tex) |
| 共通パッケージ・マクロ | [latex/preamble.tex](latex/preamble.tex) |
| 章本文・数式・表・図 | [latex/contents/Sample.tex](latex/contents/Sample.tex) |
| 文献データ | [latex/Bibliography/thesis.bib](latex/Bibliography/thesis.bib) |

**章を追加する例**

サンプルを複製して新しい章を作成します。

```bash
cp -i latex/contents/Sample.tex latex/contents/Introduction.tex
```

1. `latex/contents/Introduction.tex` の章名と本文を編集し、複製した `\label` と対応する `\ref` を新しい名前に変更します。
2. `latex/main.tex` の `\mainmatter` と `\backmatter` の間に `\subfile{contents/Introduction}` を追加します。章別ビルドでは `latex/contents/*.tex` が自動的に対象になります。
3. 外部画像を使う場合は、例えば `latex/figure/example.pdf` を置き、章原稿から `\includegraphics{\subfix{../figure/example.pdf}}` で参照します。

**新しい章と画像は既定では自動でコミットされません。** GitHub Actions で使う場合は、3.1 の手順で原稿と画像も一緒に**手動で**コミットしてください。

### 2.4. （任意）Dropbox を使った PDF の共有

Dropbox を使い、オンライン上でのPDF 閲覧や関係者への共有が可能です。こちらも、GitHubActions の実行に合わせて定期更新されます。  
なお、デフォルトで GitHub Actions が Dropbox にアップロードするのは全体版の `thesis.pdf` だけです。

1. [Dropbox App Console](https://www.dropbox.com/developers/apps) でアプリを作成します。アプリ専用フォルダーに保存する場合は **App folder** を選び、**Permissions** で `files.content.write` を有効にします。
2. アプリの **Settings** で App key と App secret を確認します。[Dropbox のオフラインアクセス手順](https://dropbox.tech/developers/using-oauth-2-0-with-offline-access) に従い、`token_access_type=offline` で認可コードを取得し、トークン交換の応答から `refresh_token` を控えます。
3. 自分の GitHub リポジトリで **Settings → Secrets and variables → Actions** を開き、次の値を登録します。認証情報は原稿や設定ファイルに書き込まないでください。

   | 登録先 | 名前 | 値 |
   | --- | --- | --- |
   | [Secrets](https://docs.github.com/ja/actions/how-tos/write-workflows/choose-what-workflows-do/use-secrets) | `DROPBOX_APP_KEY` | App key |
   | Secrets | `DROPBOX_APP_SECRET` | App secret |
   | Secrets | `DROPBOX_REFRESH_TOKEN` | 手順 2 の `refresh_token` |
   | [Variables](https://docs.github.com/ja/actions/how-tos/write-workflows/choose-what-workflows-do/use-variables) | `DROPBOX_PDF_PATH` | 保存先のファイルパス（例 `/thesis.pdf`） |

4. 3.2.1 の手順でデフォルトブランチのワークフローを手動実行し、Dropbox に PDF が保存されたことを確認します。**同じパスにあるファイルは上書きされます。**
5. Dropbox で PDF の **共有** を開き、閲覧できる相手を確認して[共有リンクを作成](https://help.dropbox.com/ja-jp/share/create-and-share-link)します。

同期を停止するには `DROPBOX_PDF_PATH` を削除します。この場合も GitHub Actions による PDF の生成は通常通り行われます。

### 2.5. （任意）VS Code で編集・ビルドする

VScode の拡張機能により、Latex 編集やGit commit を便利に行うことができます。

#### 2.5.1. 拡張機能を追加する

VS Code の **ファイル → フォルダーを開く** で、`.vscode/` と `latex/` がある `TeXBridge` フォルダーを開きます。左側の **拡張機能** で、次の表の ID を検索し、必要なものを選んで **インストール** をクリックします。

このレポジトリでは以下の拡張機能を推奨します。それぞれのリンクから、Visual Studio Marketplace の説明ページを開けます。

| 拡張機能 | 検索する ID | 用途 |
| --- | --- | --- |
| [LaTeX Workshop](https://marketplace.visualstudio.com/items?itemName=James-Yu.latex-workshop) | `James-Yu.latex-workshop` | TeX のコンパイルと PDF のプレビュー |
| [GitDoc](https://marketplace.visualstudio.com/items?itemName=vsls-contrib.gitdoc) | `vsls-contrib.gitdoc` | 保存した原稿の自動コミット（任意） |
| [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) | `ms-vscode-remote.remote-containers` | Docker コンテナー内での編集とビルド |
| [Git Graph](https://marketplace.visualstudio.com/items?itemName=mhutchie.git-graph) | `mhutchie.git-graph` | ブランチとコミット履歴の表示 |

- **ローカルの TeX を使う場合**は、2.2.1 の環境を用意し、LaTeX Workshop をインストールします。
- **Docker を使う場合**は、ホスト側に Dev Containers をインストールします。Docker を起動し、**F1 → Dev Containers: Reopen in Container** を実行します。2.2.2 の `docker compose run` は不要です。[devcontainer.json](.devcontainer/devcontainer.json) に従い、LaTeX Workshop、GitDoc、Git Graph がコンテナー側に**自動で**インストールされます。設定やマウントを変更した場合は **F1 → Dev Containers: Rebuild Container** を実行します。

#### 2.5.2. LaTeX Workshop でコンパイルして PDF を表示する

1. エクスプローラーで [latex/main.tex](latex/main.tex) を開きます。
2. **F1 → LaTeX Workshop: Build with recipe** を実行し、**TeXBridge (upLaTeX → PDF)** を選択します。
3. ビルドが完了したら、**F1 → LaTeX Workshop: View LaTeX PDF file** で全体版を開きます。
4. 章原稿を編集して保存します。[ワークスペース設定](.vscode/settings.json) で保存時の自動ビルド（`onSave`）が有効になっているため、プレビューで変更を確認できます。

**よく使うショートカットキー**

次の操作は、VS Code で `.tex` ファイルを開き、原稿にカーソルを置いて行います。macOS の `⌘` は Command、`⌥` は Option キーです。

| 操作 | Windows・Linux | macOS | 使いどころ |
| --- | --- | --- | --- |
| 保存 | `Ctrl+S` | `⌘+S` | 編集内容を保存し、このリポジトリの設定で自動ビルドする |
| 手動ビルド | `Ctrl+Alt+B` | `⌘+⌥+B` | 保存後にもう一度コンパイルする |
| PDF を表示 | `Ctrl+Alt+V` | `⌘+⌥+V` | ビルドした PDF をプレビューで開く |
| 原稿から PDF に移動 | `Ctrl+Alt+J` | `⌘+⌥+J` | カーソル位置に対応する箇所を PDF 上で確認する（SyncTeX） |
| LaTeX Workshop を開く | `Ctrl+Alt+X` | `⌘+⌥+X` | サイドバーからビルドやプレビューの操作を選ぶ |

例えば、長い章の途中にある数式を修正したら、保存してビルドの完了を待ちます。数式の行にカーソルを置いて「原稿から PDF に移動」を使うと、該当ページを直接確認できます。キーが反応しない場合は、**F1** でコマンドパレットを開き、`LaTeX Workshop` と入力して操作を選びます。

全体版のプレビューには `latex/main.pdf` を使います。配布用の `build/pdf/` を更新するには、**ターミナル → 新しいターミナル** で 2.3 のコマンドを実行します。詳しい設定は LaTeX Workshop の[ビルド手順](https://github.com/James-Yu/LaTeX-Workshop/wiki/Compile)と [PDF プレビューの説明](https://github.com/James-Yu/LaTeX-Workshop/wiki/View)を参照してください。

#### 2.5.3. GitDoc で自動コミットを設定する

GitDoc を有効にすると、原稿を保存したときにコミットまで一貫して行えます。設定をすれば、push まで自動化できます。  
デフォルトでは無効にしています。

以下の例は、**原稿を保存したら待ち時間なしでコミットし、GitHub への送信は手動で行う** 設定です。設定の参考にご利用ください。

1. ターミナルで `git remote -v` と `git status --short --branch` を実行し、接続先、作業中のブランチ、コミットに含めたくない変更が残っていないかを確認します。
2. **F1 → Preferences: Open Workspace Settings (JSON)** で [.vscode/settings.json](.vscode/settings.json) を開きます。
3. 既存の `"gitdoc.enabled": false,` の行を次の設定に置き換えます。後ろの LaTeX Workshop の設定は残します。

```jsonc
  "gitdoc.filePattern": "**/*.{tex,bib}",
  "gitdoc.autoCommitDelay": 0,
  "gitdoc.autoPush": "off",
  "gitdoc.autoPull": "off",
  "gitdoc.pullOnOpen": false,
  "gitdoc.enabled": true,
```

**各設定の役割**

| 設定項目 | 設定例 | 何を決めるか |
| --- | --- | --- |
| `gitdoc.enabled` | `true` | 自動コミットを有効にします。`false` に戻すと停止します。 |
| `gitdoc.filePattern` | `"**/*.{tex,bib}"` | 自動コミットを開始する条件を指定します。この例では `.tex` または `.bib` に変更があると開始します。**コミットに含む対象は制限していない**ので注意してくださ |
| `gitdoc.autoCommitDelay` | `0` | Git が変更を検知してからコミットするまでの待ち時間をミリ秒で指定します。`0` で待ち時間をなくします。 |
| `gitdoc.autoPush` | `"off"` | 手元のコミットを GitHub に自動送信しません。`"onCommit"` にするとコミットのたびに送信します。 |
| `gitdoc.autoPull` | `"off"` | 作業中に GitHub 側の変更を自動で取り込みません。`"onPush"` にするとプッシュ時に取り込みます。 |
| `gitdoc.pullOnOpen` | `false` | VS Code でリポジトリを開いたときの自動取り込みを止めます。起動時の動作は `autoPull` と別に設定します。 |

**保存のたびに記録するか、複数の変更をまとめるか**

上の例では、原稿を編集して `Ctrl+S`（macOS は `⌘+S`）で保存すると、GitDoc が変更を検知してコミットします。変更がなければコミットは作成されません。VS Code の **ファイル → 自動保存** が有効な場合は、自動保存でもコミットが発生します。

こまめに保存しながら履歴をまとめたい場合は、`gitdoc.autoCommitDelay` を `30000`（30 秒）に変更します。待ち時間中に Git が新たな変更を検知すると、そこから再び 30 秒待ちます。

**拡張子やフォルダーで自動コミットの条件を絞る**

上の設定例の `gitdoc.filePattern` の値を、次のいずれかに置き換えます。`**` は任意の階層、`*` はフォルダーの区切りを含まない任意の文字列を表します。

| 自動コミットのきっかけにするファイル | `gitdoc.filePattern` の値 |
| --- | --- |
| TeX 原稿のみ | `"**/*.tex"` |
| TeX 原稿と文献データ | `"**/*.{tex,bib}"` |
| `latex/contents/` 以下の章原稿のみ | `"**/latex/contents/**/*.tex"` |
| サンプルの章ファイル 1 つ | `"**/latex/contents/Sample.tex"` |

> **コミットに含めるファイルを厳密に限定したい場合**
>
> [GitDoc の実装](https://github.com/lostintangent/gitdoc/blob/master/src/watcher.ts)では、条件に合う変更が見つかると、ほかの変更もまとめてコミットされることがあります。例えば、章原稿の保存時に編集中の `README.md` や `.vscode/settings.json` も含まれる可能性があります。章原稿だけを確実に記録するには、先に **F1 → GitDoc: Disable** で自動コミットを停止し、次のようにファイルを指定します。

```bash
git diff HEAD -- latex/contents/Sample.tex
git commit -m "Update sample chapter" -- latex/contents/Sample.tex
```

**自動コミットを確認してからプッシュする**

1. GitDoc を有効にした状態で `latex/contents/Sample.tex` の本文を編集して保存します。設定した待ち時間が過ぎたら、`git show --name-only --oneline HEAD` で最新のコミットと含まれるファイルを確認します。
2. `main` ブランチで `git log --oneline origin/main..HEAD` を実行し、まだ GitHub に送っていないコミットを確認します。
3. 送信する内容に問題がなければ `git push` を実行します。別の端末で編集した変更を取り込むときは `git pull` を実行します。

コミットが作成されない場合は、ファイルが 3.1 の Git 管理対象に含まれているか、VS Code の **問題** パネルにエラーが出ていないかを確認してください。GitDoc は既定で、エラーのあるファイルの自動コミットを見送ります。

なお、**`.vscode/settings.json` は Git の管理対象です。** 自分だけで使う設定はコミットに含めないことをおすすめします。

## 3. その他

### 3.1. Git の管理範囲

[ルートの .gitignore](.gitignore) と [latex/.gitignore](latex/.gitignore) で、共有するファイルを指定しています。

| 既定の扱い | 対象 |
| --- | --- |
| Git で管理 | README、共有設定、ビルドスクリプト、ワークフロー、サンプル原稿・文献 |
| Git から除外 | 新規の章や画像、生成した PDF、中間ファイル、個人用マウント設定 |

既存のサンプルに書き込んだ内容はコミット対象です。GitHub Actions はリモートにあるファイルを使用するため、ローカルだけにある章や画像は参照できません。

例えば、2.3 で追加した章と画像を共有するには、`latex/.gitignore` の末尾に次の行を追加します。

```gitignore
!/contents/Introduction.tex
!/figure/
/figure/*
!/figure/example.pdf
```

変更をステージし、対象と差分を確認してからコミットします。画像を使わない場合は、上の例の `figure` に関する行と、次の `git add` の画像パスを省きます。

```bash
git add latex/.gitignore latex/main.tex latex/contents/Introduction.tex latex/figure/example.pdf
git status --short -uall
git diff --cached
git commit -m "Add introduction and example figure"
git push
```

### 3.2. GitHub Actions の編集

設定ファイルは [.github/workflows/build-thesis.yml](.github/workflows/build-thesis.yml) です。

#### 3.2.1. ワークフローの流れ

毎日 **日本時間 03:17** にデフォルトブランチで実行する設定です。手動で実行する場合は、GitHub の **Actions → Build TeXBridge PDFs → Run workflow** でブランチを選びます。[手動実行](https://docs.github.com/ja/actions/how-tos/manage-workflow-runs/manually-run-a-workflow)には、デフォルトブランチにワークフローが必要です。

1. `build` ジョブが TeX Live コンテナーで対象ブランチのファイルを取得します。
2. 全体版と章別版を順にビルドします。
3. `build/pdf/` を実行結果の **Artifacts** に `thesis-pdfs` として保存します。生成した PDF は Git にコミットしません。
4. デフォルトブランチでビルドが成功し、2.4 の設定がそろっている場合、`sync-dropbox` が全体版を Dropbox にアップロードします。

#### 3.2.2. ビルドの変更方法

| 変更したい内容 | 編集箇所 |
| --- | --- |
| 実行時刻・実行条件 | ワークフローの `on.schedule`、`on.workflow_dispatch` |
| TeX Live のイメージ | ワークフローの `jobs.build.container.image` と [.devcontainer/compose.yaml](.devcontainer/compose.yaml) の `services.thesis.image` |
| TeX エンジン・文献処理・PDF 変換 | [latex/.latexmkrc](latex/.latexmkrc) の `$latex`、`$bibtex`、`$dvipdf` |
| 全体版の入力・出力 | [scripts/build_thesis.sh](scripts/build_thesis.sh) |
| 章別版の対象・出力 | [scripts/build_chapters.sh](scripts/build_chapters.sh) |

例えば、毎日日本時間 09:00 に実行する場合は、ワークフローの `on` を次のように変更します。時刻は協定世界時（UTC）で指定します。

```yaml
on:
  schedule:
    - cron: "0 0 * * *"
  workflow_dispatch:
```

出力先を変更した場合は、ワークフローの成果物の保存先・取得先と Dropbox に送る PDF のパスも合わせます。変更後は 2.3 のコマンドでローカルビルドを確認し、GitHub にプッシュしてから手動実行で成果物を確認します。
