# TeXBridge

## 1. このリポジトリでできること

TeXBridge は、日本語と英語を含む LaTeX 原稿から、**文書全体と章ごとの PDF** を作成するテンプレートです。

- ローカルの TeX Live または Docker コンテナーで、原稿を編集・ビルドできます。
- GitHub Actions で、クラウド上で定期的に PDF を生成できます。
- 全体版を Dropbox 経由で共有できます。

## 2. 環境構築手順

### 2.1. Git でクローンして自分のリポジトリに接続する

1. Git をインストールし、GitHub で自分用の空のリポジトリを作成します。  
README、`.gitignore`、ライセンスの初期追加は省き、公開の原稿を扱う場合は **Private** を選びます。
2. 配布元と自分のリポジトリで、それぞれ **Code → HTTPS** から URL をコピーします。
3. 以下の `<配布元のURL>` と `<自分のURL>` を山括弧ごと置き換えて実行します。

```bash
git clone --origin upstream <配布元のURL> TeXBridge
cd TeXBridge
git remote add origin <自分のURL>
git remote -v
```

`upstream` が配布元、`origin` が自分のリポジトリを指していることを確認し、現在のブランチを自分のリポジトリに送ります。配布元のコミット履歴も引き継ぎます。

```bash
git push -u origin HEAD
```

以降のコマンドは、`README.md` と `scripts/` があるリポジトリのルートで実行します。

### 2.2. セットアップ

次のどちらか一方を選びます。どちらも [latex/.latexmkrc](latex/.latexmkrc) の設定で upLaTeX、upBibTeX、dvipdfmx を使います。

#### 2.2.1. ローカルの TeX を使う場合

1. 日本語組版に対応した TeX Live、latexmk、Bash、Python 3.9 以降をインストールします。TeX Live のパッケージを個別に選ぶ場合は、[プリアンブル](latex/preamble.tex) にある `subfiles`、`pxjahyper` なども含めます。
2. VS Code を使う場合は **LaTeX Workshop** 拡張機能をインストールし、リポジトリのルートを開きます。
3. ターミナルで次のコマンドを実行し、各ツールが見つかることを確認します。

```bash
command -v uplatex upbibtex dvipdfmx latexmk bash python3
python3 --version
```

#### 2.2.2. Docker コンテナーを使う場合

1. Docker Compose が使える環境（Docker Desktop など）と VS Code を用意し、**Dev Containers** 拡張機能をインストールします。
2. Docker を起動し、VS Code で `.devcontainer/` があるリポジトリのルートを開きます。
3. **F1 → Dev Containers: Reopen in Container** を実行します。初回は TeX Live のイメージを取得します。
4. VS Code の統合ターミナルで `pwd` を実行し、`/workspaces/TeXBridge` と表示されることを確認します。以降はこのターミナルを使います。

追加の資料フォルダーをマウントする場合は、`.devcontainer/.env` に `THESIS_MOUNTS_FILE=personal/mounts.yaml` を記載します。`.devcontainer/personal/mounts.yaml` の `services.local.volumes` にマウントを定義し、**Dev Containers: Rebuild Container** を実行します。

### 2.3. TeX の編集

まずサンプルの文献を検査し、全体版と章別版をビルドします。

```bash
python3 scripts/check_bibliography.py
bash scripts/build_thesis.sh
bash scripts/build_chapters.sh
```

`build/pdf/thesis.pdf`（全体版）と `build/pdf/chapters/Sample.pdf`（章別版）を開いて組版を確認します。VS Code の LaTeX Workshop では保存時にもビルドされます。`build/pdf/` の配布用 PDF を更新するときは、上記のスクリプトを再実行します。

| 編集する内容 | ファイル |
| --- | --- |
| 章の掲載順・目次・文献一覧 | [latex/main.tex](latex/main.tex) |
| 題目・著者 | [latex/authorInfo.tex](latex/authorInfo.tex) |
| 共通パッケージ・マクロ | [latex/preamble.tex](latex/preamble.tex) |
| 章本文・数式・表・図 | [latex/contents/Sample.tex](latex/contents/Sample.tex) |
| 文献データ | [latex/Bibliography/thesis.bib](latex/Bibliography/thesis.bib) |

**章を追加する例**

1. `latex/contents/Sample.tex` を `latex/contents/Introduction.tex` に複製し、章名と本文を編集します。複製した `\label` と対応する `\ref` を新しい名前に変更します。
2. `latex/main.tex` の `\mainmatter` と `\backmatter` の間に `\subfile{contents/Introduction}` を追加します。章別ビルドでは `latex/contents/*.tex` が自動的に対象になります。
3. 外部画像を使う場合は、例えば `latex/figure/example.pdf` を置き、章原稿から `\includegraphics{\subfix{../figure/example.pdf}}` で参照します。

**新しい章と画像は既定で Git の管理対象外です。** GitHub Actions で使う場合は、3.1 の手順で原稿と画像も一緒にコミットしてください。

### 2.4. （任意）Dropbox を使った PDF の共有

GitHub Actions が Dropbox にアップロードするのは全体版の `thesis.pdf` です。共有相手や閲覧権限は Dropbox で設定します。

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

同期を停止するには `DROPBOX_PDF_PATH` を削除します。GitHub Actions による PDF の生成は続きます。

## 3. その他

### 3.1. Git の管理範囲

[ルートの .gitignore](.gitignore) と [latex/.gitignore](latex/.gitignore) で、共有するファイルを指定しています。GitDoc の自動コミットは無効です。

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
2. 文献を検査し、全体版と章別版を順にビルドします。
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
