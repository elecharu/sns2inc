

/// <reference path="../../Script/reference.js" />

// 2026-12-18 공용라인이 있는 작업장: 작업장명 → 공용라인 수 (2공장 관리자 요청, 현재 M4 만)
//   M4 = 전용라인 3개(제품마다 1개) + 어떤 제품이든 만들 수 있는 공용라인 1개, 제품별 UPH 는 같다고 봄
//   1) '공용라인' 칸에서 공용라인에 만들 제품을 고르면 그 제품의 생산라인수·UPH·CAPA·부하율·근무일수가 늘어남 (저장도 이 값 그대로)
//   2) 'M4 병합' 을 켜면 생산라인수·근무시간·CAPA 수량·부하율·근무일수를 작업장 단위로 묶어서 보여줌 (값은 바꾸지 않음)
//   저장된 월을 다시 열면 공용라인 선택 여부는 생산라인수로 찾음 (전용라인이 제품마다 1개라 2 이상이면 선택된 제품)
var SHARED_LINE = { 'M4': 1 };
var SHARED_MERGE_FIELDS = ['COUNT_LINE_V', 'WORKHOURS', 'CAPAQTY_V', 'LOADFACTOR', 'WORKDAYS_EXPECTED'];

/* 페이지 접근 시 수행 */
ItsPage.Load = function () {

    ItsGrid.Create('grid1', { isCheckBoxGrid: false, isSubTotalGrid: true, allowMerging: true }, [
        column.create('작업장', 'LINENM', { width: 80, align: 'center', allowMerging: true  }),
        column.create('품목ID', 'ITEMID', { hidden: true, width: 100, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 150 }),
        column.create('품명', 'ITEMNM', { width: 200 }),    
        column.create('규격', 'ITEMSPEC', { width: 200 }),
        column.create('단가', 'SALUP', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('UPH', 'UPH', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('공용라인', 'SHAREDYN', { width: 70, align: 'center', columnType: enumColumnTypes.check, readOnly: false }),   // 2026-12-18 M4 공용라인에 만들 제품
        column.create('생산라인수', 'COUNT_LINE_V', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),   // 2026-12-18 표시용 (저장은 COUNT_LINE)
        column.create('근무시간', 'WORKHOURS', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('제품재고', 'SUMQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('안전재고', 'SAFEQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),

        column.band('생산CAPA', {}, [
            column.create('수량', 'CAPAQTY_V', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),   // 2026-12-18 표시용 (저장은 CAPAQTY)
            column.create('금액(원)', 'CAPAAMT', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),       
        ]),

        column.band('판매계획', {}, [
            column.create('수량', 'ODRQTY', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
            column.create('금액(원)', 'ODRAMT', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        ]),

        column.band('생산계획', {}, [
            column.create("재고감안계산", "STOCKYN", { width: 85, align: 'center', columnType: enumColumnTypes.check, readOnly: false }),
            column.create('수량', 'PLANQTY', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum, readOnly: false }),
            column.create('금액(원)', 'PLANAMT', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
            column.create('부하율', 'LOADFACTOR', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 1 }),
            column.create('근무일수', 'WORKDAYS_EXPECTED', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 1 }),
        ]),

        column.split()
    ]);

    ItsCombo.SetValue('sdiv1_cmb_FACTORYCD', '07');   // 공장 기본값

    var grid = ItsGrid.Get('grid1');

    // 합계 줄 부하율 = 생산계획 수량 합계 / 생산CAPA 수량 합계 × 100
    grid.formatItem.addHandler(function (s, e) {
        if (e.panel != s.columnFooters || s.columns[e.col].binding != 'LOADFACTOR' || !s.itemsSource) return;
        var plan = 0, capa = 0;
        s.rows.forEach(function (row) {
            plan += parseFloat(row.dataItem.PLANQTY) || 0;
            capa += parseFloat(row.dataItem.CAPAQTY_V) || 0;
        });
        e.cell.textContent = wijmo.Globalize.format(capa == 0 ? 0 : Math.round(plan / capa * 1000) / 10, s.columns[e.col].format);
    });

    // 2026-12-18 공용라인 칸은 공용라인 작업장 줄이고 확정 전일 때만 고칠 수 있음
    grid.beginningEdit.addHandler(function (s, e) {
        if (s.columns[e.col].binding != 'SHAREDYN') return;
        var item = s.rows[e.row].dataItem;
        if (!item || !item.SHAREDGRP || item.APPYN === true) e.cancel = true;
    });

    // 2026-12-18 'M4 병합' 을 켰을 때 공용라인 작업장 줄끼리만 병합 (근무시간 등은 값이 같아도 다른 작업장과 붙지 않게)
    var baseMergedRange = grid.getMergedRange;
    grid.getMergedRange = function (panel, r, c, clip) {
        if (panel.cellType == wijmo.grid.CellType.Cell && SHARED_MERGE_FIELDS.indexOf(panel.columns[c].binding) > -1) {
            var item = panel.rows[r].dataItem;
            var grp = item ? item.SHAREDGRP : '';
            if (!grp || ItsCheck.GetValue('chk_MERGE') != 'Y') return null;
            var rng = new wijmo.grid.CellRange(r, c);
            while (rng.row > 0 && panel.rows[rng.row - 1].dataItem && panel.rows[rng.row - 1].dataItem.SHAREDGRP == grp) rng.row--;
            while (rng.row2 < panel.rows.length - 1 && panel.rows[rng.row2 + 1].dataItem && panel.rows[rng.row2 + 1].dataItem.SHAREDGRP == grp) rng.row2++;
            return rng.rowSpan > 1 ? rng : null;
        }
        return baseMergedRange.call(this, panel, r, c, clip);
    };
};

// 2026-12-18 'M4 병합' 켜고 끄기 → 표시값만 다시 계산
ItsCheck.Event('chk_MERGE').onChanged = function () {
    CalcSharedLine();
};

// 2026-12-18 공용라인 작업장 계산
//   줄별: 생산라인수 = 전용라인 수 + (공용라인 선택 시 공용라인 수), UPH = 라인당 UPH × 생산라인수, CAPA 수량 = UPH × 근무시간
//         부하율 = 생산계획 / CAPA × 100, 근무일수 = 생산계획 / (UPH × 20시간)  (프로시저와 같은 식)
//   병합: 생산라인수·CAPA 수량은 작업장 합계, 부하율 = 계획 합계 / CAPA 합계 × 100, 근무일수 = 계획 합계 / (UPH 합계 × 20)
//         CAPA 수량은 합계줄에 한 번만 더해지도록 작업장 첫 줄에만 넣고 나머지 줄은 0 (병합돼 첫 줄 값만 보임)
function CalcSharedLine() {
    var merge = ItsCheck.GetValue('chk_MERGE') == 'Y';
    var groups = {};
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        var nm = ItsGrid.GetValue('grid1', i, 'SHAREDGRP');
        if (!nm) continue;
        if (!groups[nm]) groups[nm] = { rows: [], lines: 0, uph: 0, capa: 0, plan: 0 };
        var g = groups[nm];
        var lines = (parseFloat(ItsGrid.GetValue('grid1', i, 'COUNT_LINE_BASE')) || 0) + (IsCheckOn(ItsGrid.GetValue('grid1', i, 'SHAREDYN')) ? SHARED_LINE[nm] : 0);
        var uph = (parseFloat(ItsGrid.GetValue('grid1', i, 'UPH_LINE')) || 0) * lines;
        var capa = uph * (parseFloat(ItsGrid.GetValue('grid1', i, 'WORKHOURS')) || 0);
        var plan = parseFloat(ItsGrid.GetValue('grid1', i, 'PLANQTY')) || 0;
        var load = capa == 0 ? 0 : Math.round(plan / capa * 1000) / 10;

        ItsGrid.SetValue('grid1', i, 'COUNT_LINE', lines);
        ItsGrid.SetValue('grid1', i, 'UPH', uph);
        ItsGrid.SetValue('grid1', i, 'CAPAQTY', capa);
        ItsGrid.SetValue('grid1', i, 'CAPAAMT', capa * (parseFloat(ItsGrid.GetValue('grid1', i, 'SALUP')) || 0));
        ItsGrid.SetValue('grid1', i, 'COUNT_LINE_V', lines);
        ItsGrid.SetValue('grid1', i, 'CAPAQTY_V', capa);
        ItsGrid.SetValue('grid1', i, 'LOADFACTOR', load);
        ItsGrid.SetValue('grid1', i, 'WORKDAYS_EXPECTED', uph == 0 ? 0 : Math.round(plan / (uph * 20) * 10) / 10);
        ItsGrid.SetValue('grid1', i, 'BACKGROUND', load > 100 ? 'PINK' : ItsGrid.GetValue('grid1', i, 'BACKGROUND_BASE'));

        g.rows.push(i);
        g.lines += lines;
        g.uph += uph;
        g.capa += capa;
        g.plan += plan;
    }
    if (merge) {
        for (var nm in groups) {
            var g = groups[nm];
            var load = g.capa == 0 ? 0 : Math.round(g.plan / g.capa * 1000) / 10;
            var days = g.uph == 0 ? 0 : Math.round(g.plan / (g.uph * 20) * 10) / 10;
            for (var k = 0; k < g.rows.length; k++) {
                var r = g.rows[k];
                ItsGrid.SetValue('grid1', r, 'COUNT_LINE_V', g.lines);
                ItsGrid.SetValue('grid1', r, 'CAPAQTY_V', k == 0 ? g.capa : 0);
                ItsGrid.SetValue('grid1', r, 'LOADFACTOR', load);
                ItsGrid.SetValue('grid1', r, 'WORKDAYS_EXPECTED', days);
                ItsGrid.SetValue('grid1', r, 'BACKGROUND', load > 100 ? 'PINK' : ItsGrid.GetValue('grid1', r, 'BACKGROUND_BASE'));
            }
        }
    }
    ItsGrid.Get('grid1').invalidate();
}

// 2026-12-18 그리드 체크 칸 값 (true / 'true' / 'Y' 모두 체크로)
function IsCheckOn(v) {
    return v === true || v === 'true' || v === 'Y';
}

/* 조회 */
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid1');

    var maria = new ItsMaria('PRD1001_R01', 'LIST_MONTHPLAN');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    // 2026-12-18 표시용 칸과 공용라인 계산 기준값
    maria.store.data.forEach(function (row) {
        var cnt = parseFloat(row.COUNT_LINE) || 0;
        row.COUNT_LINE_V = row.COUNT_LINE;
        row.CAPAQTY_V = row.CAPAQTY;
        row.BACKGROUND_BASE = row.APPYN == 'Y' ? 'LIGHTGRAY' : (row.APPYN == 'N' ? 'LIGHTCYAN' : '');   // 부하율 100% 이하일 때 색 (프로시저와 같은 규칙)
        row.SHAREDGRP = SHARED_LINE[row.LINENM] != undefined ? row.LINENM : '';
        row.SHAREDYN = row.SHAREDGRP != '' && cnt > 1;   // 저장된 월: 생산라인수 2 이상이면 공용라인 선택된 제품
        row.COUNT_LINE_BASE = cnt - (row.SHAREDYN ? SHARED_LINE[row.LINENM] : 0);   // 전용라인 수
        row.UPH_LINE = cnt > 0 ? (parseFloat(row.UPH) || 0) / cnt : 0;               // 라인당 UPH
    });
    // 전용라인이 없는 제품은 같은 작업장의 라인당 UPH 를 씀 (제품별 UPH 같다고 봄)
    var lineUph = {};
    maria.store.data.forEach(function (row) {
        if (row.SHAREDGRP && row.UPH_LINE > (lineUph[row.SHAREDGRP] || 0)) lineUph[row.SHAREDGRP] = row.UPH_LINE;
    });
    maria.store.data.forEach(function (row) {
        if (row.SHAREDGRP && row.UPH_LINE == 0) row.UPH_LINE = lineUph[row.SHAREDGRP] || 0;
    });

    ItsGrid.SetStore('grid1', maria.store.YnToBool('APPYN').YnToBool('STOCKYN'));
    CalcSharedLine();   // 2026-12-18
    //ItsGrid.Get('grid1').autoSizeColumns();

    var INFO = maria.storeExtend1.GetValue(0, 'INFO') || '';
    ItsLabel.SetText('label_INFO', INFO);

    // 계획 상태별 라벨 색상 (확정됨: 파랑 / 저장됨: 초록 / 저장필요: 빨강)
    var infoColor = '#000000';
    if (INFO.indexOf('확정됨') > -1) infoColor = '#1565C0';
    else if (INFO.indexOf('저장됨') > -1) infoColor = '#2E7D32';
    else if (INFO.indexOf('저장필요') > -1) infoColor = '#D32F2F';
    ItsLabel.SetStyle('label_INFO', ItsLabel.Style.ForeColor, infoColor);


    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};


// 월간 생산계획 저장
ItsButton.EventSave = function () {
    ItsMsg.Confirm("[" + ItsMonth.GetValue('sdiv1_mon_SMONTH') + "] 월 생산계획을 [저장] 하시겠습니까?", function () {
        var maria = new ItsMaria('PRD1001_R01', 'SAVE_MONTHPLAN');

        maria.AddParam('SMONTH', ItsMonth.GetValue('sdiv1_mon_SMONTH'));

        for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
            maria.AddList('ITEMID_LIST', ItsGrid.GetValue('grid1', i, 'ITEMID'));
            maria.AddList('LINECD_LIST', ItsGrid.GetValue('grid1', i, 'LINECD'));
            maria.AddList('SALUP_LIST', ItsGrid.GetValue('grid1', i, 'SALUP'));
            maria.AddList('UPH_LIST', ItsGrid.GetValue('grid1', i, 'UPH'));
            maria.AddList('COUNTLINE_LIST', ItsGrid.GetValue('grid1', i, 'COUNT_LINE'));
            maria.AddList('WORKHOURS_LIST', ItsGrid.GetValue('grid1', i, 'WORKHOURS'));
            maria.AddList('SUMQTY_LIST', ItsGrid.GetValue('grid1', i, 'SUMQTY'));
            maria.AddList('SAFEQTY_LIST', ItsGrid.GetValue('grid1', i, 'SAFEQTY'));
            maria.AddList('CAPAQTY_LIST', ItsGrid.GetValue('grid1', i, 'CAPAQTY'));
            maria.AddList('ODRQTY_LIST', ItsGrid.GetValue('grid1', i, 'ODRQTY'));
            maria.AddList('PLANQTY_LIST', ItsGrid.GetValue('grid1', i, 'PLANQTY'));

            if (ItsGrid.GetValue('grid1', i, 'STOCKYN'))
                maria.AddList('STOCKYN_LIST', 'Y');
            else
                maria.AddList('STOCKYN_LIST', 'N');

            maria.AddList('SALODRDKEY_LIST_LIST', ItsGrid.GetValue('grid1', i, 'SALODRDKEY_LIST'));
        }

        maria.CallProc();

        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsButton.EventSearch();
    })
}

// 월간 생산계획 삭제
ItsButton.EventDelete = function () {
    ItsMsg.Confirm("[" + ItsMonth.GetValue('sdiv1_mon_SMONTH') + "] 월 생산계획을 [삭제] 하시겠습니까?", function () {
        var maria = new ItsMaria('PRD1001_R01', 'DELETE_MONTHPLAN');

        maria.AddParam('SMONTH', ItsMonth.GetValue('sdiv1_mon_SMONTH'));
        
        maria.CallProc();

        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsButton.EventSearch();
    })
}

ItsGrid.Event('grid1').onChanged = function (rowIndex, field, newValue, oldValue, type) {
    if (field == 'STOCKYN') {
        if (newValue) {
            var ODRQTY = ItsGrid.GetValue('grid1', rowIndex, 'ODRQTY');
            var SUMQTY = ItsGrid.GetValue('grid1', rowIndex, 'SUMQTY');
            var SAFEQTY = 0;
            if (ItsGrid.GetValue('grid1', rowIndex, 'SAFEQTY') != undefined && ItsGrid.GetValue('grid1', rowIndex, 'SAFEQTY') != '')
                SAFEQTY = ItsGrid.GetValue('grid1', rowIndex, 'SAFEQTY');
            ItsGrid.SetValue('grid1', rowIndex, 'PLANQTY', ODRQTY - SUMQTY + SAFEQTY);
        }
        else {
            var ODRQTY = ItsGrid.GetValue('grid1', rowIndex, 'ODRQTY');
            ItsGrid.SetValue('grid1', rowIndex, 'PLANQTY', ODRQTY);
        }
    }
    // 2026-12-18 공용라인은 작업장에서 한 제품만 (다른 줄 체크 해제)
    if (field == 'SHAREDYN' && IsCheckOn(newValue)) {
        var grp = ItsGrid.GetValue('grid1', rowIndex, 'SHAREDGRP');
        for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
            if (i != rowIndex && ItsGrid.GetValue('grid1', i, 'SHAREDGRP') == grp) ItsGrid.SetValue('grid1', i, 'SHAREDYN', false);
        }
    }
    // 2026-12-18 공용라인 작업장은 공용라인 선택·생산계획 수량이 바뀌면 다시 계산
    if ((field == 'SHAREDYN' || field == 'STOCKYN' || field == 'PLANQTY') && ItsGrid.GetValue('grid1', rowIndex, 'SHAREDGRP')) {
        CalcSharedLine();
    }
}

// 월 생산계획 확정
ItsButton.Event('btn_MPLAN_CONFIRM').onClick = function () {
    ItsMsg.Confirm("[" + ItsMonth.GetValue('sdiv1_mon_SMONTH') + "] 월 생산계획을 [확정] 하시겠습니까?", function () {
        var maria = new ItsMaria('PRD1001_R01', 'CONFIRM_MONTHPLAN');

        maria.AddParam('SMONTH', ItsMonth.GetValue('sdiv1_mon_SMONTH'));

        maria.CallProc();

        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsButton.EventSearch();
    })
}

// 월 생산계획 확정취소
ItsButton.Event('btn_MPLAN_CANCEL').onClick = function () {
    ItsMsg.Confirm("[" + ItsMonth.GetValue('sdiv1_mon_SMONTH') + "] 월 생산계획을 [확정취소] 하시겠습니까?", function () {
        var maria = new ItsMaria('PRD1001_R01', 'CANCEL_CONFIRM_MONTHPLAN');

        maria.AddParam('SMONTH', ItsMonth.GetValue('sdiv1_mon_SMONTH'));

        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsButton.EventSearch();
    })
}
