/// <reference path="../../Script/reference.js" />

/* 페이지 접근 시 수행 */
ItsPage.Load = function () {

    ItsGrid.Create('grid1', { isSubTotalGrid: true, allowMerging: 'Cells' }, [
        column.create('창고', 'WARECD', { width: 100, align: 'center', hidden: true }),
        column.create('창고', 'WARENM', { width: 100, align: 'center' }),       
        column.create('품목ID', 'ITEMID', { width: 200, align: 'center', hidden: true }),
        column.create('품목유형', 'ITEMCG', { width: 90, columnType: enumColumnTypes.combo, gpcd: 'DM100', align: 'center' }),        
        column.create('공장', 'FACTORYCD', { width: 90, columnType: enumColumnTypes.combo, gpcd: 'FACTORYCD', align: 'center' }),        
        column.create('품목코드', 'ITEMCD', { width: 200 }),        
        column.create('품명', 'ITEMNM', { width: 250 }),
        column.create('규격', 'ITEMSPEC', { width: 250 }),
        column.create('재고수량', 'LOTQTY', { width: 90, columnType: enumColumnTypes.number, groupType: enumGrouping.sum, decimalPrecision: 0 }),
        column.create('안전재고', 'SAFEQTY', { width: 90, columnType: enumColumnTypes.number, groupType: enumGrouping.sum, decimalPrecision: 0 }),
        column.create('적정재고', 'STDQTY', { width: 90, columnType: enumColumnTypes.number, groupType: enumGrouping.sum, decimalPrecision: 0 }),
        column.create('단위', 'ITEMUNIT', { width: 50, columnType: enumColumnTypes.combo, gpcd: 'DM150', align: 'center' }),
        column.split()
    ]);

    ItsGrid.Create('grid2', { isSubTotalGrid: true }, [
        column.create('로트번호', 'LOTKEY', { width: 120, align: 'center' }),
        column.create('재고수량', 'LOTQTY', { width: 90, columnType: enumColumnTypes.number, groupType: enumGrouping.sum, decimalPrecision: 0 }),
        column.create('입고일자', 'RTIME', { width: 100, align: 'center' }),
        column.split()
    ]);

    // 공장 기본값 (법인은 공장의 법인코드를 씀)
    ItsCombo.SetValue('sdiv1_combo_FACTORYCD', '07');

    // 2026-12-20 사용여부 (MSTITEM.ENDYN): 전체 / 사용중 / 사용종료, 기본 전체
    ItsCombo.SetListByArr('sdiv1_combo_ENDYN', ['전체', '사용중', '사용종료'], ['', 'N', 'Y']);
    ItsCombo.SetValue('sdiv1_combo_ENDYN', '');
};

/* 2026-11-30 김영철 공통매출 창고 (ERP 재고) 조회
     창고 = 전체            → MES 재고(COMLOT) + ERP 공통매출 창고 재고를 합쳐서 조회
     창고 = 공통매출창고     → ERP 공통매출 창고 재고만 조회
     그 밖의 창고           → MES 재고만 조회 (기존과 같음)
   ERP 는 ItsMssql(→ CONTROLLER\MssqlCall.aspx)로 EXEC MES_SAL_COMMON_WH_STOCK '07' 을 실행해 읽어 온다 (접속 정보 = COMTYPE ERPDB / STOCK) */
var ERP_WARE = '04Z100_N';   // 공통매출창고 (2공장). 창고 콤보에서 이 창고를 고르면 MES 가 아니라 ERP 재고를 조회

// ERP 프로시저 결과 컬럼 → 이 화면 컬럼. 프로시저 결과 컬럼명이 다르면 여기만 고친다 (앞에서부터 있는 컬럼을 씀)
var ERP_MAP = {
    WARECD: ['WH_CD'], ITEMID: ['ITM_ID'], ITEMCD: ['ITM_CD'], ITEMNM: ['ITM_NM'],
    ITEMSPEC: ['SPEC'], LOTKEY: ['MNG_NO'], LOTQTY: ['END_QTY'], FACTORYCD: ['FAC_CD'],
    ITEMCG: ['ITM_BC'], ITEMUNIT: ['UM_BC']   // ERP 품목유형(ITM_BC)·단위(UM_BC)는 MES 공통코드 DM100·DM150 과 같은 값
};
var erpLotRows = [];   // 마지막으로 조회한 ERP 재고 (로트 단위, 오른쪽 로트 목록용)

function erpGet(row, field) {
    var names = ERP_MAP[field];
    for (var i = 0; i < names.length; i++) {
        if (row[names[i]] != undefined && row[names[i]] != null) return row[names[i]];
    }
    return '';
}

/* 창고명 : ERP 프로시저 결과에는 창고명이 없어서 창고 콤보 목록에서 창고코드로 찾음 (없으면 코드 그대로) */
function erpWareName(wareCd) {
    var nm = $('#sdiv1_find_WARECD').siblings('ul').children('li').filter('[data-value="' + wareCd + '"]').attr('data-label');
    return (nm == undefined || nm == 'undefined' || nm == '') ? wareCd : nm;
}

/* ERP 재고 읽기 → 로트 단위 행 배열. 실패하면 null (메시지 표시는 호출한 쪽) */
function erpLoad(factorycd) {
    var mssql = new ItsMssql('', '');
    mssql.DbName = 'ERPDB';   // MssqlCall 이 공통코드 ERPDB / STOCK 의 접속 정보로 ERP 에 접속
    mssql.AddQuery("EXEC MES_SAL_COMMON_WH_STOCK '" + factorycd + "'");
    mssql.Call();
    if (mssql.isError) {
        erpLoad.errMessage = mssql.errMessage;
        return null;
    }
    return mssql.store.data.map(function (r) {
        return {
            WARECD: String(erpGet(r, 'WARECD')), WARENM: erpWareName(String(erpGet(r, 'WARECD'))),
            ITEMID: String(erpGet(r, 'ITEMID')), ITEMCG: String(erpGet(r, 'ITEMCG')), FACTORYCD: factorycd,   // ERP 공장코드는 '7' 처럼 올 수 있어 조회한 공장코드를 씀

            ITEMCD: String(erpGet(r, 'ITEMCD')), ITEMNM: String(erpGet(r, 'ITEMNM')), ITEMSPEC: String(erpGet(r, 'ITEMSPEC')),
            LOTKEY: String(erpGet(r, 'LOTKEY')), LOTQTY: Number(erpGet(r, 'LOTQTY')) || 0, SAFEQTY: 0, STDQTY: 0, ITEMUNIT: String(erpGet(r, 'ITEMUNIT'))
        };
    });
}

/* 조회조건에 맞는 ERP 로트만 남기기. ERP 에는 안전재고가 없으므로 그 조건이 있으면 ERP 는 제외
   2026-12-02 키워드: 품목코드·품명·로트번호에 포함 (MES 프로시저와 같은 조건)
   2026-12-29 키워드에 규격 추가 */
function erpFilter(rows, itemId, lotKey, itemCg, keyword, condition) {
    if (condition) return [];
    var kw = keyword.toUpperCase();
    return rows.filter(function (r) {
        return r.LOTQTY > 0
            && (itemCg == '' || r.ITEMCG.indexOf(itemCg) > -1)
            && (itemId == '' || r.ITEMID.indexOf(itemId) > -1)
            && (lotKey == '' || r.LOTKEY.toUpperCase().indexOf(lotKey.toUpperCase()) > -1)
            && (kw == '' || r.ITEMCD.toUpperCase().indexOf(kw) > -1 || r.ITEMNM.toUpperCase().indexOf(kw) > -1 || r.ITEMSPEC.toUpperCase().indexOf(kw) > -1 || r.LOTKEY.toUpperCase().indexOf(kw) > -1);
    });
}

/* 조회 */
ItsButton.EventSearch = function () {

    ItsGrid.Clear('grid2');
    // 2026-12-03 창고 여러 개 선택: 값 = '창고,창고' ('' = 전체). 공통매출창고만 고르면 ERP 만, 공통매출창고가 들어 있으면 ERP 도
    var wareCd = ItsCombo.GetValue('sdiv1_find_WARECD') || '';
    var wareList = wareCd == '' ? [] : wareCd.split(',');
    var onlyErp = (wareList.length == 1 && wareList[0] == ERP_WARE);
    var withErp = (wareCd == '' || wareList.indexOf(ERP_WARE) > -1);
    // 2026-12-20 사용여부 = 사용종료면 사용종료 품목 재고만 → ERP 공통매출창고 재고는 사용종료 여부를 몰라 뺌
    if (ItsCombo.GetValue('sdiv1_combo_ENDYN') == 'Y') withErp = false;
    var data = [];

    if (!onlyErp) {
        var maria = new ItsMaria('PRD4001_S01', 'LIST_COMLOT');
        maria.AddPanel('sdiv1');
        maria.AddParam('COMPANYCD', ItsFind.GetRef01('sdiv1_find_ITEMID'));   // 법인 = 선택한 공장의 법인코드
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        data = maria.store.data;
    }

    erpLotRows = [];
    if (withErp) {
        var lots = erpLoad(ItsCombo.GetValue('sdiv1_combo_FACTORYCD') || '07');
        if (lots == null) {
            ItsMsg.Alert(erpLoad.errMessage);   // ERP 가 안 되면 MES 재고만 보여줌 (공통매출창고만 고른 경우는 빈 화면)
        } else {
            var cond = String(ItsCheck.GetValue('sdiv1_check_CONDITION')).toUpperCase();
            erpLotRows = erpFilter(lots,
                ItsFind.GetValue('sdiv1_find_ITEMID') || '', ItsText.GetValue('txt_LOTKEY') || '',
                ItsCombo.GetValue('sdiv1_find_ITEMCG') || '', ItsText.GetValue('sdiv1_text_KEYWORD') || '',
                cond == 'Y' || cond == 'TRUE');

            // 왼쪽 목록은 창고+품목 단위로 합산
            var sum = {};
            var erpItems = [];
            erpLotRows.forEach(function (r) {
                var k = r.WARECD + '|' + r.ITEMID;
                if (sum[k] == undefined) {
                    sum[k] = {
                        WARECD: r.WARECD, WARENM: r.WARENM, ITEMID: r.ITEMID, ITEMCG: r.ITEMCG, FACTORYCD: r.FACTORYCD,
                        ITEMCD: r.ITEMCD, ITEMNM: r.ITEMNM, ITEMSPEC: r.ITEMSPEC, ITEMUNIT: r.ITEMUNIT,
                        LOTQTY: 0, SAFEQTY: 0, STDQTY: 0, BACKGROUND: '', FROM_ERP: 'Y'
                    };
                    erpItems.push(sum[k]);
                }
                sum[k].LOTQTY += r.LOTQTY;
            });
            erpItems.sort(function (a, b) { return (a.WARECD + a.ITEMCD) < (b.WARECD + b.ITEMCD) ? -1 : 1; });
            data = data.concat(erpItems);
        }
    }

    var store = new Store('store', data);
    ItsGrid.SetStore('grid1', store);
    ItsGrid.Get('grid1').autoSizeColumns();
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(store.Length()));

};

ItsGrid.Event('grid1').onSelect = function (rowIndex) {

    // ERP 공통매출 창고 줄이면 조회해 둔 ERP 로트에서 보여줌
    var sel = ItsGrid.GetRowData('grid1', rowIndex);
    if (sel != undefined && sel.FROM_ERP == 'Y') {
        var lots = erpLotRows.filter(function (r) { return r.WARECD == sel.WARECD && r.ITEMID == sel.ITEMID; })
                             .map(function (r) { return { LOTKEY: r.LOTKEY, LOTQTY: r.LOTQTY, RTIME: '' }; });
        ItsGrid.SetStore('grid2', new Store('store', lots));
        ItsGrid.Get('grid2').autoSizeColumns();
        return;
    }

    var maria = new ItsMaria('PRD4001_S01', 'INFO_COMLOT');
    maria.AddPanel('sdiv1');
    maria.AddParam('COMPANYCD', ItsFind.GetRef01('sdiv1_find_ITEMID'));   // 법인 = 선택한 공장의 법인코드
    maria.AddRecord('grid1', rowIndex);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    ItsGrid.SetStore('grid2', maria.store);
    ItsGrid.Get('grid2').autoSizeColumns();
}

ItsText.Event('txt_LOTKEY').onKeyEnter = function () {
    ItsButton.EventSearch();
}

ItsText.Event('sdiv1_text_KEYWORD').onKeyEnter = function () {
    ItsButton.EventSearch();
}

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD)
   2026-11-30 창고 목록은 2공장 창고 전체(WARECD_FAC2_ALL)로 고정이라 공장을 바꿔도 다시 채우지 않음 */
ItsCombo.Event('sdiv1_combo_FACTORYCD').onChanged = function (value) {

    var companycd = $('#sdiv1_combo_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('sdiv1_find_ITEMID', companycd);
    ItsFind.SetRef03('sdiv1_find_ITEMID', value);
}