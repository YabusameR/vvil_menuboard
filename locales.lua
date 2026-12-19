-- Text shown to players. The Japanese text is the key; add a table here to support another language
Locales = {
    ja = {},
    en = {
        ['うまくいきませんでした'] = 'Something went wrong',
        ['%s は %d文字までです'] = '%s can be up to %d characters',
        ['題名'] = 'Title',
        ['説明'] = 'Description',
        ['見出しは %d個までです'] = 'A menu can have up to %d headings',
        ['見出し'] = 'Heading',
        ['品名'] = 'Item',
        ['値段'] = 'Price',
        ['その画像のリンクは使えません'] = 'That image link is not allowed',
        ['品は全部で %d個までです'] = 'A menu can have up to %d items',
        ['権限がありません'] = 'You are not allowed to do that',
        ['少し待ってからもう一度'] = 'Wait a moment and try again',
        ['ほかの人が先に書き換えました。開き直してください'] = 'Someone else changed it first. Open it again',
        ['保存しました'] = 'Saved',
        ['一覧から消しました。前の版から戻せます'] = 'Removed. You can bring it back from earlier versions',
        ['前の版に戻しました'] = 'Earlier version restored',
    },
}

function T(key)
    local lang = Locales[Config.Locale] or Locales.en
    return lang[key] or key
end
