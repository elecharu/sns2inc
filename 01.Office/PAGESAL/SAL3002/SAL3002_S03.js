/* SAL3002_S03: 영업관리 ▶ 재고 입출고 조회 (일일 마감) */
/* 양식: 생산관리팀 "일일 마감 (2공장 - 외부 재고출고나 이동이력 조회)". 2공장과 외부(1공장, 외주처, 고객사) 사이의 입출고 이력 */
/* 구분: 외주반출, 외주간이동, 외주입고, 출하이동, 사업장간이동, 구매 (2026-12-01 변경, 프로시저 SAL3002_S03 주석 참고) */

/// <reference path="../../Script/reference.js" />

/* 페이지 로드 */
ItsPage.Load = function () {
    // 하루치 조회가 기본
    ItsDateRange.SetInitValueFrom('dr_DATE', ItsHelper.GetYearMonthDay());
    ItsDateRange.SetInitValueTo('dr_DATE', ItsHelper.GetYearMonthDay());

    // 2026-12-24 그리드 아래 합계 줄에 수량·시편수량 합계
    ItsGrid.Create('grid1', { isCheckBoxGrid: false, isSubTotalGrid: true }, [
        column.create('구분', 'GUBUN', { width: 110, align: 'center' }),
        column.create('일자', 'IODATE', { width: 90, align: 'center' }),
        column.create('거래처명', 'CUSTNM', { width: 180 }),
        column.create('명세서번호', 'DOCNO', { width: 130, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 140 }),
        column.create('품목명', 'ITEMNM', { width: 350 }),
        column.create('규격', 'ITEMSPEC', { width: 180 }),
        column.create('로트번호', 'LOTKEY', { width: 140, align: 'center' }),   // 2026-12-01 숨김 → 수량 왼쪽에 표시 (리포트는 품목별 합계라 없음)
        column.create('수량', 'QTY', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        column.create('시편수량', 'TESTQTY', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),   // 2026-12-01 제일 오른쪽
        column.split()
    ]);
};

/* 조회 */
ItsButton.EventSearch = function () {
    var maria = new ItsMaria('SAL3002_S03', 'LIST');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store);
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};

/* 인쇄 (2026-12-02): [인쇄] → 인쇄 항목 선택 팝업 (왼쪽 체크, 오른쪽 미리보기) → 팝업 [인쇄] 로 리포트 출력
   고른 항목만 리포트 칸으로 나오고, 프로시저 PRINT 가 그 항목으로 묶어 수량·시편수량을 합침 (로트번호를 빼면 품목별, 넣으면 로트별)
   그리드는 건드리지 않음. 고른 항목은 이 PC 에 기억 (처음엔 로트번호만 뺀 전부 = 예전 리포트) */
var PRINT_COLS = [   // 리포트 칸 순서 (S03.Designer.cs 와 같음). fixed = 늘 나옴
    { key: 'GUBUN', label: '구분', fixed: true },
    { key: 'IODATE', label: '일자' },
    { key: 'CUSTNM', label: '거래처명' },
    { key: 'DOCNO', label: '명세서번호' },
    { key: 'ITEMCD', label: '품목코드' },
    { key: 'ITEMNM', label: '품목명' },
    { key: 'ITEMSPEC', label: '규격' },
    { key: 'LOTKEY', label: '로트번호' },
    { key: 'QTY', label: '수량', fixed: true, num: true },
    { key: 'TESTQTY', label: '시편수량', num: true }
];
var PRINT_COLS_DEFAULT = 'IODATE,CUSTNM,DOCNO,ITEMCD,ITEMNM,ITEMSPEC,TESTQTY';
var PRINT_COLS_STORE = 'SAL3002_S03_PRINTCOLS';
var PRINT_PREVIEW_MAX = 300;   // 미리보기는 앞쪽 이만큼만 (인쇄는 전부)

ItsButton.EventPrint = function () {
    if (ItsGrid.Length('grid1') == 0) {
        ItsMsg.Alert('먼저 조회하세요.');
        return;
    }

    var saved = PRINT_COLS_DEFAULT;
    try { saved = localStorage.getItem(PRINT_COLS_STORE) || PRINT_COLS_DEFAULT; } catch (e) { }
    var on = saved.split(',');
    $('.chk-printcol').each(function () { this.checked = on.indexOf(this.value) > -1; });

    DrawPrintPreview();
    ItsPop.Open('pop_PRINT');
};

/* 체크를 바꿀 때마다 기억하고 미리보기 다시 그림 */
$(document).on('change', '.chk-printcol', function () {
    try { localStorage.setItem(PRINT_COLS_STORE, GetPrintCols()); } catch (e) { }
    DrawPrintPreview();
});

/* 고른 인쇄 항목 (쉼표 구분, 고정 항목 제외) */
function GetPrintCols() {
    var cols = [];
    $('.chk-printcol').each(function () { if (this.checked) cols.push(this.value); });
    return cols.join(',');
}

/* 미리보기 자료: 그리드(로트별) 줄을 고른 항목으로 묶어 수량·시편수량 합계 (프로시저 PRINT 와 같은 규칙)
   - 구분은 늘 기준, 품목코드·품목명·규격 중 하나라도 고르면 품목으로 묶음, 고르지 않은 항목은 빈칸
   - 순서는 그리드 순서(구분 정렬순 → 일자 …)에서 처음 나온 순 */
function PrintPreviewRows(cols) {
    var on = cols.split(',');
    var has = function (k) { return on.indexOf(k) > -1; };
    var byItem = has('ITEMCD') || has('ITEMNM') || has('ITEMSPEC');
    var num = function (v) { var n = parseFloat((v == undefined ? '' : v).toString().replace(/,/g, '')); return isNaN(n) ? 0 : n; };

    var groups = {}, order = [];
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        var r = ItsGrid.GetRowData('grid1', i);
        var key = [r.GUBUN,
                   has('IODATE') ? r.IODATE : '',
                   has('CUSTNM') ? r.CUSTNM : '',
                   has('DOCNO') ? r.DOCNO : '',
                   byItem ? [r.ITEMCD, r.ITEMNM, r.ITEMSPEC].join('|') : '',
                   has('LOTKEY') ? r.LOTKEY : ''].join('§');
        if (groups[key] == undefined) {
            groups[key] = {
                GUBUN: r.GUBUN,
                IODATE: has('IODATE') ? r.IODATE : '',
                CUSTNM: has('CUSTNM') ? r.CUSTNM : '',
                DOCNO: has('DOCNO') ? r.DOCNO : '',
                ITEMCD: has('ITEMCD') ? r.ITEMCD : '',
                ITEMNM: has('ITEMNM') ? r.ITEMNM : '',
                ITEMSPEC: has('ITEMSPEC') ? r.ITEMSPEC : '',
                LOTKEY: has('LOTKEY') ? r.LOTKEY : '',
                QTY: 0, TESTQTY: 0
            };
            order.push(key);
        }
        groups[key].QTY += num(r.QTY);
        groups[key].TESTQTY += num(r.TESTQTY);
    }
    return order.map(function (k) { return groups[k]; });
}

/* 미리보기 표 그리기 (고른 항목 칸만, 맨 아래 합계) */
function DrawPrintPreview() {
    var cols = GetPrintCols();
    var on = cols.split(',');
    var show = PRINT_COLS.filter(function (c) { return c.fixed || on.indexOf(c.key) > -1; });
    var rows = PrintPreviewRows(cols);
    var esc = function (s) { return $('<div/>').text(s == undefined ? '' : s).html(); };
    var fmt = function (n) { return n ? Math.round(n).toLocaleString() : ''; };

    var sumQty = 0, sumTest = 0;
    rows.forEach(function (r) { sumQty += r.QTY; sumTest += r.TESTQTY; });

    // 2026-12-02 가로 스크롤 없게: 표는 팝업 폭에 맞추고(100%), 긴 글자(품목명·거래처 등)는 줄바꿈. 숫자 칸만 한 줄
    var th = 'border:1px solid #999; background:#d9d9d9; padding:3px 6px; white-space:nowrap;';
    var td = 'border:1px solid #bbb; padding:3px 6px; word-break:break-all;';
    var h = '<table style="border-collapse:collapse; font-size:12px; width:100%;"><tr>';
    show.forEach(function (c) { h += '<th style="' + th + '">' + c.label + '</th>'; });
    h += '</tr>';
    rows.slice(0, PRINT_PREVIEW_MAX).forEach(function (r) {
        h += '<tr>';
        show.forEach(function (c) {
            h += c.num ? '<td style="' + td + 'text-align:right; white-space:nowrap;">' + fmt(r[c.key]) + '</td>'
                       : '<td style="' + td + '">' + esc(r[c.key]) + '</td>';
        });
        h += '</tr>';
    });
    h += '<tr>';
    show.forEach(function (c, i) {
        var v = i == 0 ? '합계' : c.key == 'QTY' ? fmt(sumQty) : c.key == 'TESTQTY' ? fmt(sumTest) : '';
        h += '<td style="' + td + 'font-weight:bold;' + (c.num ? 'text-align:right;' : '') + '">' + v + '</td>';
    });
    h += '</tr></table>';

    $('#printPreview').html(h);
    $('#printPreviewInfo').text('인쇄 미리보기: ' + rows.length + '줄'
        + (rows.length > PRINT_PREVIEW_MAX ? ' (앞 ' + PRINT_PREVIEW_MAX + '줄만 표시, 인쇄는 전부)' : '')
        + (on.indexOf('LOTKEY') > -1 ? ' · 로트별' : ' · 로트번호를 빼서 품목별 합계'));
}

/* 팝업 [인쇄]: 조회기간 + 고른 항목으로 리포트(SAL3002.exe S03) 출력 (뷰어 팝업 없이 CallPop) */
ItsButton.Event('btn_PRINT_GO').onClick = function () {
    var rpt = new ItsXtraRpt('SAL3002_S03');
    rpt.AddParam('SDATE', ItsDateRange.GetValueFrom('dr_DATE'));
    rpt.AddParam('EDATE', ItsDateRange.GetValueTo('dr_DATE'));
    rpt.AddParam('PRINTCOLS', GetPrintCols() || 'NONE');   // 하나도 안 고르면 NONE (빈값이면 프로시저·리포트가 기본 항목으로 봄)
    // 2026-12-09 조회조건 구분·품목·LOT번호도 인쇄에 같이 적용
    rpt.AddParam('GUBUN', ItsCombo.GetValue('cmb_GUBUN'));
    rpt.AddParam('ITEMID', ItsFind.GetValue('find_ITEMID'));
    rpt.AddParam('LOTKEY', $.trim(ItsText.GetValue('txt_LOTKEY')));
    rpt.CallPop();
    if (rpt.isError) {
        ItsMsg.Alert(rpt.errMessage);
        return;
    }
    ItsPop.Close('pop_PRINT');
};

ItsButton.Event('btn_PRINT_CLOSE').onClick = function () {
    ItsPop.Close('pop_PRINT');
};
