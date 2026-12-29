/// <reference path="../../Script/reference.js" />

/* BOM정보 (역전개) 2026-12-08
   왼쪽에서 원자재·반제품을 고르면 오른쪽에 그 품목이 들어가는 상위 품목을 최상위까지 보여준다 (MST1001_S01 의 반대 방향) */

/* 페이지 로드 시 수행 */
ItsPage.Load = function () {

    /* 그리드 생성 */
    ItsGrid.Create('grid1', { isCheckBoxGrid: false }, [
        column.create("공장", "FACTORYCD", { width: 100, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FACTORYCD' }),
        column.create("품목유형", "ITEMCG", { width: 70, columnType: enumColumnTypes.combo, gpcd: 'DM100', align: 'center' }),
        column.create("품목ID", "ITEMID", { hidden: true, width: 100}),
        column.create("품목코드", "ITEMCD", { width: 100 }),
        column.create("품명", "ITEMNM", { width: 250 }),
        column.create("종료여부", "ENDYN", { width: 100, columnType: enumColumnTypes.check }),
        column.split()
    ]);

    // 모품목량·소요량·투입공정 = 이 줄 품목(모품목)의 BOM 에서 바로 위 줄 품목(자품목) 값
    // 누적소요량 = 이 줄 품목 1개에 들어가는 선택 품목 수량
    ItsGrid.Create('grid2', { isCheckBoxGrid: true }, [
        column.create('BOMKEY', 'BOMSEQ', { width: 50, align: 'center', hidden: true }),
        column.create('Lv', 'LEVEL', { width: 40, align: 'center' }),
        column.create("품목코드", "ITEMCD", { width: 250, align: 'left' }),
        column.create("품목유형", "ITEMCG", { width: 70, columnType: enumColumnTypes.combo, gpcd: 'DM100', align: 'center' }),
        column.create("품목ID", "ITEMID", { hidden: true, width: 100 }),
        column.create("품명", "ITEMNM", { width: 250 }),

        column.create("모품목량", "MUSAGE", { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 2 }),
        column.create("소요량", "CUSAGE", { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 2 }),
        column.create("누적소요량", "ACCQTY", { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 3 }),

        column.create("공장", "FACTORYCD", { width: 70 }),
        column.create("투입공정", "PRCCD", { width: 70 }),
        column.create("공정명", "PRCNM", { width: 100 }),
        column.split()
    ]);

    // 접기/펴기. 줄 순서가 BOM 트리 순서(IDX)라서, 어떤 줄 바로 아래로 LEVEL 이 더 큰 줄들이 그 상위 품목이다
    var grid2 = ItsGrid.Get('grid2');
    grid2.allowSorting = false;   // 정렬하면 트리 순서가 깨진다

    grid2.formatItem.addHandler(function (s, e) {
        if (e.panel != s.cells) return;
        if (s.columns[e.col].binding != 'ITEMCD') {
            e.cell.style.removeProperty('padding-left');   // 셀 DOM 을 다른 열에 다시 쓸 때 들여쓰기가 남지 않게
            return;
        }
        var item = s.rows[e.row].dataItem;
        if (item == null) return;

        var hasChild = e.row + 1 < s.rows.length && Number(s.rows[e.row + 1].dataItem.LEVEL) > Number(item.LEVEL);
        // ItsGrid.css 의 .wj-cell.wj-align-left { padding-left: 2px !important } 를 이기려면 important 필요
        e.cell.style.setProperty('padding-left', (Number(item.LEVEL) * 16 + 2) + 'px', 'important');
        e.cell.style.cursor = hasChild ? 'pointer' : '';

        // 아이콘 칸(폭 16px)은 하위가 없는 줄도 비워 둬서 품목코드 시작 위치를 맞춘다
        // 2026-12-08 아이콘은 +/− 상자 (펼침 = −, 접힘 = +)
        var mark = document.createElement('span');
        mark.style.cssText = 'display:inline-block; width:16px; vertical-align:middle;';
        if (hasChild) {
            var box = document.createElement('span');
            box.style.cssText = 'display:block; width:11px; height:11px; line-height:9px; border:1px solid #888; background:#fff;'
                + ' font-size:11px; text-align:center; color:#333; box-sizing:border-box;';
            box.textContent = item.FOLDYN == 'Y' ? '+' : '−';
            mark.appendChild(box);
        }
        e.cell.textContent = '';
        e.cell.appendChild(mark);
        e.cell.appendChild(document.createTextNode(item.ITEMCD == null ? '' : item.ITEMCD));
    });

    grid2.addEventListener(grid2.hostElement, 'click', function (e) {
        var ht = grid2.hitTest(e);
        if (ht.panel != grid2.cells || ht.row < 0 || ht.col < 0 || grid2.columns[ht.col].binding != 'ITEMCD') return;
        if (ht.row + 1 >= grid2.rows.length || Number(grid2.rows[ht.row + 1].dataItem.LEVEL) <= Number(grid2.rows[ht.row].dataItem.LEVEL)) return;

        var item = grid2.rows[ht.row].dataItem;
        item.FOLDYN = item.FOLDYN == 'Y' ? 'N' : 'Y';
        SHOW_TREE();
    });

    ItsCombo.SetValue('cmb_FACTORYCD', '07');
};

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD) */
ItsCombo.Event('cmb_FACTORYCD').onChanged = function (value) {
    var companycd = $('#cmb_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('sdiv1_find_ITEMID', companycd);
    ItsFind.SetRef03('sdiv1_find_ITEMID', value);
};

/* 조회 */
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid2');

    var maria = new ItsMaria('MST1001_S02', 'LIST_ITEM');

    maria.AddPanel('sdiv1');
    maria.AddParam('COMPANYCD', ItsFind.GetRef01('sdiv1_find_ITEMID'));   // 법인 = 선택한 공장의 법인코드

    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store.YnToBool('ENDYN'));

    ItsGrid.Get('grid1').autoSizeColumns();

    ItsMsg.Toast(maria.store.Length() + '건이 조회되었습니다.');
};

/* 품목선택시 상위 BOM 조회 */
ItsGrid.Event('grid1').onSelect = function (rowIndex, field) {
    var maria = new ItsMaria('MST1001_S02', 'LIST_BOM');

    maria.AddRecord('grid1', rowIndex);

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid2', maria.store);
    ItsGrid.Get('grid2').autoSizeColumns();
}

/* 접힌 줄(FOLDYN = 'Y')의 하위 줄은 숨기고 나머지는 보이게 */
function SHOW_TREE() {
    var grid2 = ItsGrid.Get('grid2');
    var foldLevel = -1;   // 지금 접혀 있는 줄의 LEVEL. 이보다 깊은 줄은 숨긴다

    grid2.deferUpdate(function () {
        for (var i = 0; i < grid2.rows.length; i++) {
            var item = grid2.rows[i].dataItem;
            var level = Number(item.LEVEL);

            if (foldLevel > -1 && level > foldLevel) {
                grid2.rows[i].visible = false;
                continue;
            }

            grid2.rows[i].visible = true;
            foldLevel = item.FOLDYN == 'Y' ? level : -1;
        }
    });
}
