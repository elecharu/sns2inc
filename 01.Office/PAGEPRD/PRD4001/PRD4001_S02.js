/// <reference path="../../Script/reference.js" />

/* 페이지 접근 시 수행 */
ItsPage.Load = function () {

    ItsGrid.Create('grid1', { isSubTotalGrid: true, allowMerging: 'Cells' }, [
        column.create('창고', 'WARECD', { width: 100, align: 'center', hidden: true }),
        column.create('창고', 'WARENM', { width: 100, align: 'center' }),        
        column.create('품목유형', 'ITEMCG', { width: 90, columnType: enumColumnTypes.combo, gpcd: 'DM100', align: 'center' }),
        column.create('공장', 'FACTORYCD', { width: 90, columnType: enumColumnTypes.combo, gpcd: 'FACTORYCD', align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 200 }),
        column.create('품명', 'ITEMNM', { width: 250 }),
        column.create('규격', 'ITEMSPEC', { width: 250 }),        
        column.create('로트번호', 'LOTKEY', { width: 200, align: 'center' }),
        column.create('재고수량', 'LOTQTY', { width: 90, columnType: enumColumnTypes.number, groupType: enumGrouping.sum, decimalPrecision: 0 }),
        column.create('단위', 'ITEMUNIT', { width: 50, columnType: enumColumnTypes.combo, gpcd: 'DM150', align: 'center' }),
        column.split()
    ]);

    // 공장 기본값 (법인은 공장의 법인코드를 씀)
    // 2026-12-02 2공장 기본값. 변경 이벤트로 품목 find 의 법인·공장도 같이 맞춤
    ItsCombo.SetValue('sdiv1_combo_FACTORYCD', '07', true);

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

/* ERP 재고 읽기 → 로트 단위 행 배열. 실패하면 null (메시지는 erpLoad.errMessage) */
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
            LOTKEY: String(erpGet(r, 'LOTKEY')), LOTQTY: Number(erpGet(r, 'LOTQTY')) || 0, ITEMUNIT: String(erpGet(r, 'ITEMUNIT'))
        };
    });
}

/* 조회 */
ItsButton.EventSearch = function () {

    // 2026-12-03 창고 여러 개 선택: 값 = '창고,창고' ('' = 전체). 공통매출창고만 고르면 ERP 만, 공통매출창고가 들어 있으면 ERP 도
    var wareCd = ItsCombo.GetValue('sdiv1_find_WARECD') || '';
    var wareList = wareCd == '' ? [] : wareCd.split(',');
    var onlyErp = (wareList.length == 1 && wareList[0] == ERP_WARE);
    var withErp = (wareCd == '' || wareList.indexOf(ERP_WARE) > -1);
    // 2026-12-20 사용여부 = 사용종료면 사용종료 품목 재고만 → ERP 공통매출창고 재고는 사용종료 여부를 몰라 뺌
    if (ItsCombo.GetValue('sdiv1_combo_ENDYN') == 'Y') withErp = false;
    var data = [];

    if (!onlyErp) {
        var maria = new ItsMaria('PRD4001_S02', 'LIST_COMLOT');
        maria.AddPanel('sdiv1');
        maria.AddParam('COMPANYCD', ItsFind.GetRef01('sdiv1_find_ITEMID'));   // 법인 = 선택한 공장의 법인코드
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        data = maria.store.data;
    }

    if (withErp) {
        var lots = erpLoad(ItsCombo.GetValue('sdiv1_combo_FACTORYCD') || '07');
        if (lots == null) {
            ItsMsg.Alert(erpLoad.errMessage);   // ERP 가 안 되면 MES 재고만 보여줌 (공통매출창고만 고른 경우는 빈 화면)
        } else {
            // 2026-12-02 키워드: 품목코드·품명·로트번호에 포함 (MES 프로시저와 같은 조건)
            var itemId = ItsFind.GetValue('sdiv1_find_ITEMID') || '';
            var lotKey = (ItsText.GetValue('txt_LOTKEY') || '').toUpperCase();
            var itemCg = ItsCombo.GetValue('sdiv1_find_ITEMCG') || '';
            var kw = (ItsText.GetValue('sdiv1_text_KEYWORD') || '').toUpperCase();
            var erpData = lots.filter(function (r) {
                return r.LOTQTY > 0
                    && (itemCg == '' || r.ITEMCG.indexOf(itemCg) > -1)
                    && (itemId == '' || r.ITEMID.indexOf(itemId) > -1)
                    && (lotKey == '' || r.LOTKEY.toUpperCase().indexOf(lotKey) > -1)
                    && (kw == '' || r.ITEMCD.toUpperCase().indexOf(kw) > -1 || r.ITEMNM.toUpperCase().indexOf(kw) > -1 || r.LOTKEY.toUpperCase().indexOf(kw) > -1);
            });
            erpData.sort(function (a, b) { return (a.WARECD + a.ITEMCD + a.LOTKEY) < (b.WARECD + b.ITEMCD + b.LOTKEY) ? -1 : 1; });
            data = data.concat(erpData);
        }
    }

    var store = new Store('store', data);
    ItsGrid.SetStore('grid1', store);
    ItsGrid.Get('grid1').autoSizeColumns();
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(store.Length()));

};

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