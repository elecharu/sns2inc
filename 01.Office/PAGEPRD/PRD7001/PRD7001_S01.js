/* PRD7001_S01: 생산관리 ▶ 생산팀 소모품 발주대비 입고조회 (2026-12-09) */
/* 발주 품목 1건 = 1줄로 발주량·입고량·미입고량을 본다.
   발주 조건: 소모품(법인 60, 품목유형 소모자재 DM100750, 2공장 07 등록 품목),발주상태 발주승인·납품진행·발주완결·강제완결(MM110201·300·500·700), 삭제 발주 품목 제외 */

/// <reference path="../../Script/reference.js" />

/* 규칙 툴팁 문구 (프로시저 PRD7001_S01 의 조건과 같게 고칠 것)
   {글자} = 체크박스 툴팁에서 주황색 굵은 글자, ※ 로 시작하는 줄 = 회색, 첫 줄 [ ] = 굵게
   그리드 머리글(브라우저 기본 툴팁)은 색을 못 넣으므로 { } 만 떼고 보여준다 */
var TIP_RULE_INQTY = '{입고량} : 현장 소모품 입고등록(TML1030_R01)에서 이 발주 품목으로 입고한 수량 합계';
var TIP_RULE_REMAIN = '{미입고량} : 발주량 - 입고량';

var TIP_REMAINYN = '[미입고만]\n'
                 + '체크하면 미입고량이 남은 발주 품목만 조회\n\n'
                 + TIP_RULE_INQTY + '\n'
                 + TIP_RULE_REMAIN + '\n'
                 + '※ 품목유형 소모자재이고 2공장 품목인 발주 중 발주상태가 발주승인·납품진행·발주완결·강제완결인 발주 품목만 조회';

var TIP_GRID = {
    INQTY: TIP_RULE_INQTY,
    REMAINQTY: TIP_RULE_REMAIN + '\n남은 수량이 있으면 빨간 글자',
    LASTINDATE: '이 발주 품목을 마지막으로 입고한 일자'
};

/* 조회조건 컨트롤에 여러 줄 툴팁 (TQM4001_S02 와 같음)
   include.js 가 jQuery UI 뒤에 Bootstrap 3.3.2 를 불러서 $.fn.tooltip 은 Bootstrap 것이다.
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

/* 그리드 머리글에 마우스를 대면 툴팁 (tips = { 필드: 문구 }) */
function SET_HEADER_TIP(gridId, tips) {
    ItsGrid.Get(gridId).formatItem.addHandler(function (s, e) {
        if (e.panel.cellType != wijmo.grid.CellType.ColumnHeader) return;
        var tip = tips[e.panel.columns[e.col].binding];
        // 그리드가 셀을 재사용하므로 툴팁 없는 칸은 지운다
        e.cell.title = tip ? tip.replace(/[{}]/g, '') : '';
        e.cell.style.cursor = tip ? 'help' : '';
    });
}

/* 페이지 접근 시 수행 */
ItsPage.Load = function () {

    ItsGrid.Create('grid1', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        column.create('발주일자', 'MTRODRDATE', { width: 90, align: 'center' }),
        column.create('발주번호', 'MTRODRKEY', { width: 120, align: 'center' }),
        column.create('순번', 'MTRODRSEQ', { width: 50, align: 'center' }),
        column.create('발주상태', 'MTRODRSTTNM', { width: 80, align: 'center' }),
        column.create('업체', 'CUSTNM', { width: 160 }),
        column.create('소모품코드', 'ITEMCD', { width: 130 }),
        column.create('소모품명', 'ITEMNM', { width: 220 }),
        column.create('규격', 'ITEMSPEC', { width: 150 }),
        column.create('단가', 'MTRODRPRICE', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 2 }),
        column.create('발주량', 'ODRQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('입고량', 'INQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('미입고량', 'REMAINQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('최종입고일', 'LASTINDATE', { width: 90, align: 'center' }),
        column.split()
    ]);

    // 미입고량이 남은 줄은 미입고량 칸 빨간 글자
    ItsGrid.Get('grid1').formatItem.addHandler(function (s, e) {
        if (e.panel.cellType != wijmo.grid.CellType.Cell) return;
        if (e.panel.columns[e.col].binding != 'REMAINQTY') return;
        var item = e.panel.rows[e.row].dataItem;
        e.cell.style.color = (item && item.REMAINQTY > 0) ? 'red' : '';
    });

    // 규칙 있는 곳은 마우스를 대면 규칙 상세
    SET_MULTILINE_TIP($('#chk_REMAINYN').closest('.ItsCheck_table'), TIP_REMAINYN);
    SET_HEADER_TIP('grid1', TIP_GRID);

    // 발주일자 기본값: 이번 달 1일 ~ 오늘
    ItsDateRange.SetInitValueFrom('dateR', ItsHelper.GetYearMonth() + '-01');
};

/* 조회 */
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid1');

    var maria = new ItsMaria('PRD7001_S01', 'LIST_MTRODRD');
    maria.AddPanel('sdiv1');
    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store);
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};
