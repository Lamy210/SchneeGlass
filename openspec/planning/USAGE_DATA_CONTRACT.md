# 利用量データモデル
値は optional + provenance + observed_at + unit + aggregation scope + availability (known/unknown/unsupported/stale)。contextはsession・最終API応答由来/推定を区別、input/output/cache tokensはprovider/model/sessionと累積/差分を区別。quotaはprovider/account/plan/window/reset時刻（取得元由来、推定リセットは別）をキーとする。account同一性が確認できない場合合算禁止。API換算推定costはcurrency/model/価格version/計測範囲を明示し実請求額ではない。Router値は別provider adapterが承認されるまでUnknown。値の欠損を0にしない、負数/NaN/無限/overflow/不正percentを拒否、counter resetと再接続を区別。raw account IDや認証情報は保存しない。履歴はメモリの有界metadataのみ。Status Lineの対応fieldをversionごとのfixtureで確認し実際の意味と単位に従う。Compactは開始/完了を独立観測。

## 欠損・順序・表示
metric keyはprovider/source epoch/session generation/metric type/scope/window/modelを明示。計測単位/価格versionは推定元から取得できた場合のみ保持。新しいstatuslineにfieldがない場合は直前値を現在値に転用せず、last observed値とUnknownを分離。epochが違う累積値を差分計算しない。同一accountと確認できる場合もquotaは最大/最新の適切な観測を採用し加算しない。accountが不明なら各観測を別々に表示。provider/model/effortが提供されない場合はUnsupported。正確な現在contextやrate limit到達を無条件に保証しない。
