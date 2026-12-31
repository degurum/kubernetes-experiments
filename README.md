# Kubernetes Experiments

Kubernetesの挙動を段階的に検証し、再現できる手順・manifest・整理した結果・記事草稿を残す公開リポジトリです。実験ごとに手順と記録用の構成を置き、期待する挙動と実測結果を分けて記録します。

## 検証計画

| 計画 | 保存先 | 進め方 |
| --- | --- | --- |
| [API ServerとRBAC](https://github.com/degurum/kubernetes-experiments/issues/1) | [experiments/api-server-rbac](experiments/api-server-rbac/) | 正常なAPI操作と監査 → 許可・拒否 → 権限照会と実操作 → RBACの発展的な検証 |
| [認証経路と監査の限界](https://github.com/degurum/kubernetes-experiments/issues/2) | [experiments/authentication](experiments/authentication/) | 標準構成の認証 → 診断ログ → API到達前の失敗 → 必要時の外部認証・後続範囲 |
| [CNI・Service・NetworkPolicy](experiments/cni-networking/) | [experiments/cni-networking](experiments/cni-networking/) | Calico＋kube-proxy → DNS・readiness・Policyの観測 → Cilium replacementで再構築・比較 |

各段階で「仮説／条件／最小操作／応答とログ／結論・限界／後片付け」を記録します。最初の記事は各計画の1〜3を範囲とし、後続の検証は段階を分けます。PSAを含むAdmission制御は今回の対象外です。

## リポジトリの役割

| リポジトリ | 管理するもの |
| --- | --- |
| kubernetes-experiments | 実験手順・manifest・整理した結果・記事草稿 |
| [automation_kubernetes](https://github.com/degurum/automation_kubernetes) | ラボの環境構築・回収 |

## ディレクトリ

- `experiments/`: 各検証の手順とmanifestを置く場所
- `results/`: 条件・観測事実・結論・限界を整理した結果
- `articles/`: 検証結果から作る記事草稿

## Codex Cloud

実機がない環境でも、[CI](.github/workflows/trivy.yml) と同じ対象をローカルで検査できます。Linux の Bash と Trivy（CI は v0.75.0）を用意し、リポジトリのルートで実行します。環境提供の `/workspace/.setup/activate` に Trivy のパスが設定されている場合は、提供元と内容を確認して同じ Bash で `. /workspace/.setup/activate` を実行します。

```bash
trivy --version
bash scripts/check-cloud.sh
```

ローカルと CI は同じスクリプトで、毎回 Markdown を含むリポジトリ全体の秘密情報を検査します。`experiments/` が空か、通常ファイルの `README.md` しかない場合は、設定検査を省いたことを表示します。ほかのファイルが一つでもあれば、YAML の有無にかかわらず `experiments/` 全体を設定検査（HIGH・CRITICAL）にかけます。検出、ディレクトリの欠落、検査エラーは非ゼロ終了です。

ローカルではキャッシュ、なければ Trivy 内蔵のルールを使います。CI では `--ci` を指定してルールの更新を許可するため、結果が異なる場合があります。

実際の API 応答、権限、監査ログ、後片付けは実験時に確認し、[結果](results/) に検証条件とともに記録します。静的検査のために認証情報を持ち込んだり、ラボを作成したりする必要はありません。

## 公開する記録

秘密値、トークン、秘密鍵、Authorizationヘッダー、kubeconfig、生ログ、不要なAWS識別情報はcommitしません。ログ例は公開用に無害化した抜粋を使います。記事の公開は別途判断します。
