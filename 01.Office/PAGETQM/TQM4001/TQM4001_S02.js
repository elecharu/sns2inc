/// <reference path="../../Script/reference.js" />

var X_MAX = 30;   // 시료 열 수 (프로시저 TQM4001_S02 LIST_VALUE 의 X01~X30 과 같게)

/* 규칙 툴팁 문구 (프로시저 TQM4001_S02 머리말의 규칙과 같게 고칠 것)
   {글자} = 체크박스 툴팁에서 주황색 굵은 글자 (규칙 이름), ※ 로 시작하는 줄 = 회색, 첫 줄 [ ] = 굵게
   그리드 머리글(브라우저 기본 툴팁)은 색을 못 넣으므로 { } 만 떼고 보여준다 */
var TIP_RULE_NG = '{규격 NG} : 검사할 때 판정이 NG 인 검사';
var TIP_RULE_OUT = '{관리이탈} : 줄의 X-Bar 가 등록 X-Bar UCL 보다 크거나 LCL 보다 작을 때,\n'
                 + '               또는 R 이 등록 R UCL 보다 클 때 (R 은 시료 2개 이상일 때만)\n'
                 + '※ 관리한계는 TQM4001_R01 에서 등록한 값. 0 인 한계는 등록 안 한 것으로 보고 비교하지 않음';
var TIP_RULE_NUM = '숫자인 검사값만 계산 (글자·빈칸은 뺌)';

var TIP_OUTONLY = '[관리한계 이탈만]\n'
                + '체크하면 기간 안에 관리이탈이 1건 이상인 SPC 관리항목만 조회\n'
                + '([규격 NG만] 도 체크하면 둘 다 있는 항목만)\n\n'
                + TIP_RULE_OUT;

var TIP_NGONLY = '[규격 NG만]\n'
               + '체크하면 기간 안에 규격 NG 가 1건 이상인 SPC 관리항목만 조회\n'
               + '([관리한계 이탈만] 도 체크하면 둘 다 있는 항목만)\n\n'
               + TIP_RULE_NG;

/* 조회조건 컨트롤에 여러 줄 툴팁
   include.js 가 jQuery UI 뒤에 Bootstrap 3.3.2 를 불러서 $.fn.tooltip 은 Bootstrap 것이다 (MasterBase.js 의 공통 호출도 Bootstrap 툴팁).
   Bootstrap 은 기본으로 글자 그대로 넣어 줄바꿈이 사라지므로, 이 요소에만 html 툴팁을 따로 걸고 \n 을 <br> 로 바꾼다 */
function SET_MULTILINE_TIP($el, text) {
    var html = $.map(text.split('\n'), function (line, idx) {
        var h = $('<a>').text(line).html()                                              // 글자 이스케이프
            .replace(/  /g, ' &nbsp;')                                                  // 들여쓰기 공백도 살림
            .replace(/\{([^}]+)\}/g, '<span style="color:#FFD666; font-weight:bold;">$1</span>');   // 규칙 이름 주황
        if (idx == 0 && line.charAt(0) == '[') return '<b>' + h + '</b>';               // 제목 줄 굵게
        if (line.charAt(0) == '※') return '<span style="color:#BBBBBB;">' + h + '</span>';   // 참고 줄 회색
        return h;
    }).join('<br>');
    $el.attr('title', html).css('cursor', 'help');
    $el.tooltip({
        html: true,
        placement: 'bottom',
        container: 'body',
        template: '<div class="tooltip" role="tooltip"><div class="tooltip-arrow"></div>'
                + '<div class="tooltip-inner" style="max-width:560px; text-align:left; white-space:normal; line-height:1.6;"></div></div>'
    });
}

var TIP_ITEM = {
    STDJUDGE: '검사규격 : TQC1001_R02 에서 입력한 판정기준 (사용중 리비전)',
    TQMCNT: '검사횟수 : 기간 안에 이 항목을 검사한 횟수',
    NUMCNT: '값 개수 : 기간 안 숫자 검사값 개수 (L/R 항목은 L·R 값 각각 1개)\n' + TIP_RULE_NUM,
    MINVAL: '최소 : 기간 안 숫자 검사값 중 가장 작은 값\n' + TIP_RULE_NUM,
    MAXVAL: '최대 : 기간 안 숫자 검사값 중 가장 큰 값\n' + TIP_RULE_NUM,
    AVGVAL: '평균 : 기간 안 숫자 검사값 전체 평균\n' + TIP_RULE_NUM,
    CPK: 'TQM4001_R01 에서 등록한 CPK',
    PPK: 'TQM4001_R01 에서 등록한 PPK',
    XBAR_UCL: 'TQM4001_R01 에서 등록한 X-Bar 관리상한 (0 = 미등록)',
    XBAR_LCL: 'TQM4001_R01 에서 등록한 X-Bar 관리하한 (0 = 미등록)',
    R_UCL: 'TQM4001_R01 에서 등록한 R 관리상한 (0 = 미등록)',
    NGCNT: TIP_RULE_NG + ' 건수\n1건 이상이면 빨간 글자',
    OUTCNT: TIP_RULE_OUT + '\n관리이탈이 있었던 검사 건수 (L·R 중 하나라도 이탈이면 1건). 1건 이상이면 빨간 글자'
};

var TIP_VALUE = {
    LRSIDE: 'L/R 유무 항목은 L(왼쪽)·R(오른쪽) 두 줄로 보여줌',
    XBAR: 'X-Bar : 이 줄 시료값의 평균\n' + TIP_RULE_NUM + '\n노란 칸 = 등록 X-Bar UCL 초과 또는 LCL 미만 (0 인 한계는 비교 안 함)',
    RVAL: 'R : 이 줄 시료값의 최대 - 최소 (시료 2개 이상일 때만)\n' + TIP_RULE_NUM + '\n노란 칸 = 등록 R UCL 초과 (0 이면 비교 안 함)',
    JUDGENM: '판정 : 검사할 때 입력된 판정 (OK / NG)\nNG 이면 그 줄 시료값과 판정이 빨간 글자'
};

/* 그리드 머리글에 마우스를 대면 툴팁 (tips = { 필드: 문구 }) */
function SET_HEADER_TIP(gridId, tips) {
    ItsGrid.Get(gridId).formatItem.addHandler(function (s, e) {
        if (e.panel.cellType != wijmo.grid.CellType.ColumnHeader) return;
        var tip = tips[e.panel.columns[e.col].binding];
        // 그리드가 셀을 재사용하므로 툴팁 없는 칸은 지운다
        e.cell.title = tip ? tip.replace(/[{}]/g, '') : '';   // { } 색 표시는 뗀다
        e.cell.style.cursor = tip ? 'help' : '';
    });
}

/* 페이지 로드 */
ItsPage.Load = function () {
    // 위: SPC 관리항목(TQM4001_R01 에서 체크한 품목 × 검사항목) 요약. 고르면 아래에 검사값
    ItsGrid.Create('grid_ITEM', { isCheckBoxGrid: false }, [
        column.create('품목ID', 'ITEMID', { width: 100, align: 'center', hidden: true }),
        column.create('품목유형', 'ITEMCG', { width: 80, columnType: enumColumnTypes.combo, gpcd: 'DM100', align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 130 }),
        column.create('품명', 'ITEMNM', { width: 180 }),
        column.create('검사항목코드', 'STDCD', { width: 90, hidden: true }),
        column.create('검사항목', 'STDNM', { width: 130 }),
        column.create('세부항목', 'STDPART', { width: 90, align: 'center' }),
        column.create('세부공정', 'PRCDETAIL', { width: 90, columnType: enumColumnTypes.combo, gpcd: 'PRCDETAIL', align: 'center' }),
        column.create('특성', 'FEATURE', { width: 70, align: 'center' }),
        column.create('검사규격', 'STDJUDGE', { width: 150 }),
        column.create('검사횟수', 'TQMCNT', { width: 70, columnType: enumColumnTypes.number }),
        column.create('값 개수', 'NUMCNT', { width: 70, columnType: enumColumnTypes.number }),
        column.create('최소', 'MINVAL', { width: 80, align: 'right' }),
        column.create('최대', 'MAXVAL', { width: 80, align: 'right' }),
        column.create('평균', 'AVGVAL', { width: 80, align: 'right' }),
        column.create('등록 CPK', 'CPK', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 3 }),
        column.create('등록 PPK', 'PPK', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 3 }),
        column.create('X-Bar UCL', 'XBAR_UCL', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 3 }),
        column.create('X-Bar LCL', 'XBAR_LCL', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 3 }),
        column.create('R UCL', 'R_UCL', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 3 }),
        column.create('규격 NG', 'NGCNT', { width: 70, columnType: enumColumnTypes.number }),
        column.create('관리이탈', 'OUTCNT', { width: 70, columnType: enumColumnTypes.number }),
        column.split()
    ]);

    // 아래: 고른 관리항목의 검사 1회 = 1줄 (L/R 유무 항목은 L·R 두 줄, 검사 정보 칸은 셀병합). 시료 = X1~Xn 열
    var columns = [
        column.create('검사일자', 'TQMDATE', { width: 90, align: 'center', allowMerging: true }),
        column.create('검사시각', 'TQMTIME', { width: 70, align: 'center', allowMerging: true }),
        column.create('주야', 'DNTPNM', { width: 50, align: 'center', allowMerging: true }),
        column.create('작업장', 'LINENM', { width: 100, align: 'center', allowMerging: true }),
        column.create('라인', 'EQMNM', { width: 100, align: 'center', allowMerging: true }),
        column.create('공정', 'PRCNM', { width: 80, align: 'center', allowMerging: true }),
        column.create('L/R', 'LRSIDE', { width: 40, align: 'center' })
    ];
    for (var i = 1; i <= X_MAX; i++) {
        columns.push(column.create('X' + i, 'X' + (i < 10 ? '0' : '') + i, { width: 70, align: 'center', hidden: true }));
    }
    columns.push(column.create('X-Bar', 'XBAR', { width: 80, align: 'right' }));
    columns.push(column.create('R', 'RVAL', { width: 70, align: 'right' }));
    columns.push(column.create('판정', 'JUDGENM', { width: 50, align: 'center', allowMerging: true }));
    columns.push(column.create('검사자', 'EMPNM', { width: 80, align: 'center', allowMerging: true }));
    columns.push(column.create('리비전', 'REVNUM', { width: 60, align: 'center', allowMerging: true }));
    columns.push(column.create('X-Bar이탈', 'XBAROUT', { width: 50, hidden: true }));
    columns.push(column.create('R이탈', 'ROUT', { width: 50, hidden: true }));
    columns.push(column.create('묶음', 'ROWGRP', { width: 60, hidden: true }));
    columns.push(column.split());
    ItsGrid.Create('grid_VALUE', { isCheckBoxGrid: false, isSubTotalGrid: false, allowMerging: 'Cells' }, columns);

    // 셀병합: 같은 검사(ROWGRP)의 L·R 줄만 합친다 (PRD5001_S02 와 같음)
    ItsGrid.Get('grid_VALUE').mergeManager.getMergedRange = function (panel, r, c, clip) {
        if (panel.cellType != 1 || !panel.columns[c].allowMerging) return null;   // 1 = 데이터 셀
        var same = function (i) {
            var a = panel.rows[i].dataItem, b = panel.rows[r].dataItem;
            return a && b && a.ROWGRP != undefined && a.ROWGRP == b.ROWGRP;
        };
        var rng = new wijmo.grid.CellRange(r, c);
        while (rng.row > 0 && same(rng.row - 1)) rng.row--;
        while (rng.row2 < panel.rows.length - 1 && same(rng.row2 + 1)) rng.row2++;
        return (rng.row == rng.row2) ? null : rng;
    };

    // 2026-12-08 규칙 있는 곳은 마우스를 대면 규칙 상세가 보이게 (title 툴팁, 여러 줄은 \n)
    SET_MULTILINE_TIP($('#chk_OUTONLY').closest('.ItsCheck_table'), TIP_OUTONLY);
    SET_MULTILINE_TIP($('#chk_NGONLY').closest('.ItsCheck_table'), TIP_NGONLY);
    SET_HEADER_TIP('grid_ITEM', TIP_ITEM);
    SET_HEADER_TIP('grid_VALUE', TIP_VALUE);

    ItsDateRange.SetInitValueFrom('dateR_TQMDATE', ItsHelper.GetYearMonth() + '-01');
    ItsCombo.SetValue('cmb_FACTORYCD', '07');   // 공장 기본값 (onChanged 로 품목 find 법인·공장도 들어감)
};

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD) */
ItsCombo.Event('cmb_FACTORYCD').onChanged = function (value) {
    var companycd = $('#cmb_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('find_ITEMID', companycd);
    ItsFind.SetRef03('find_ITEMID', value);
};

/* 조회: SPC 관리항목 요약 */
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid_ITEM');
    ItsGrid.Clear('grid_VALUE');

    var maria = new ItsMaria('TQM4001_S02', 'LIST_ITEM');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid_ITEM', maria.store);
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));

    // 규격 NG·관리이탈 건수가 있으면 빨간 글자
    var grid = ItsGrid.Get('grid_ITEM');
    grid.deferUpdate(function () {
        for (var r = 0; r < ItsGrid.Length('grid_ITEM'); r++) {
            if (parseInt(ItsGrid.GetValue('grid_ITEM', r, 'NGCNT'), 10) > 0) ItsGrid.SetCellForeColor('grid_ITEM', r, 'NGCNT', '#FF0000');
            if (parseInt(ItsGrid.GetValue('grid_ITEM', r, 'OUTCNT'), 10) > 0) ItsGrid.SetCellForeColor('grid_ITEM', r, 'OUTCNT', '#FF0000');
        }
    });
};

/* 관리항목 선택: 그 항목의 검사값 */
ItsGrid.Event('grid_ITEM').onSelect = function (rowIndex, field) {
    ItsGrid.Clear('grid_VALUE');
    if (rowIndex == undefined || rowIndex < 0) return;

    var maria = new ItsMaria('TQM4001_S02', 'LIST_VALUE');
    maria.AddPanel('sdiv1');
    maria.AddParam('KEY_ITEMID', ItsGrid.GetValue('grid_ITEM', rowIndex, 'ITEMID'));
    maria.AddParam('KEY_STDCD', ItsGrid.GetValue('grid_ITEM', rowIndex, 'STDCD'));
    maria.AddParam('KEY_STDPART', ItsGrid.GetValue('grid_ITEM', rowIndex, 'STDPART'));
    maria.AddParam('KEY_PRCDETAIL', ItsGrid.GetValue('grid_ITEM', rowIndex, 'PRCDETAIL'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    // 시료 열은 조회 결과 중 가장 많은 시료 수까지만 보인다 (최소 1)
    var xCount = 1;
    maria.store.data.forEach(function (row) {
        var n = parseInt(row.SAMPLECNT, 10);
        if (!isNaN(n) && n > xCount) xCount = n;
    });
    if (xCount > X_MAX) xCount = X_MAX;

    var grid = ItsGrid.Get('grid_VALUE');
    for (var i = 1; i <= X_MAX; i++) {
        var xf = 'X' + (i < 10 ? '0' : '') + i;
        grid.columns[ItsGrid.$colIndex('grid_VALUE', xf)].visible = i <= xCount;
    }

    ItsGrid.SetStore('grid_VALUE', maria.store);

    // 판정 NG(검사규격 벗어남) = 그 줄 값·판정 빨간 글자, 관리이탈 = X̄ / R 칸 노란 바탕
    // SetCell*Color 가 호출마다 다시 그리므로 묶어서 한 번에
    grid.deferUpdate(function () {
        for (var r = 0; r < ItsGrid.Length('grid_VALUE'); r++) {
            if (ItsGrid.GetValue('grid_VALUE', r, 'XBAROUT') == 'Y') ItsGrid.SetCellBackColor('grid_VALUE', r, 'XBAR', '#FFF2A8');
            if (ItsGrid.GetValue('grid_VALUE', r, 'ROUT') == 'Y') ItsGrid.SetCellBackColor('grid_VALUE', r, 'RVAL', '#FFF2A8');

            if (ItsGrid.GetValue('grid_VALUE', r, 'JUDGENM') != 'NG') continue;
            ItsGrid.SetCellForeColor('grid_VALUE', r, 'JUDGENM', '#FF0000');
            for (var k = 1; k <= xCount; k++) {
                var f = 'X' + (k < 10 ? '0' : '') + k;
                if (ItsHelper.ToString(ItsGrid.GetValue('grid_VALUE', r, f)).trim() != '') ItsGrid.SetCellForeColor('grid_VALUE', r, f, '#FF0000');
            }
        }
    });
};
