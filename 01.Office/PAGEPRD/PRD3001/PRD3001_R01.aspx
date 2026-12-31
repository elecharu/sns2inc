<%-- 생산관리 ▶ 생산실적 관리 (작업지시 → 공정 현황 → 실적 조회·수정·삭제) --%>

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="PRD3001_R01.aspx.cs" Inherits="PRD3001_R01" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="PRD3001_R01.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:dateRange runat="server" Label="지시일자" ID="dateR_INSDATE" FieldFrom="SDATE" FieldTo="EDATE" />
        <Its:text runat="server" Label="작업지시번호" ID="txt_PRDINSKEY" Field="PRDINSKEY" />
        <Its:combo runat="server" Label="진행상태" ID="cmb_WORKSTT" Field="WORKSTT" GPCD="*WORKSTT" InputWidth="100" />
        <Its:combo runat="server" Label="작업장" ID="cmb_LINECD" Field="LINECD" GPCD="*LINECD" REF01="07" REF02="%" />
        <Its:combo runat="server" Label="공정" ID="cmb_PRCCD" Field="PRCCD" GPCD="*PRCCD_LINEPRC" />
        <Its:combo runat="server" Label="라인" ID="cmb_EQMCD" Field="EQMCD" GPCD="*EQMCD_LINE" />
        <Its:combo runat="server" Label="공장" ID="cmb_FACTORYCD" Field="FACTORYCD" GPCD="FACTORYCD" InputWidth="120"/>
        <Its:find runat="server" Label="품목" ID="find_ITEMID" Field="ITEMID" GPCD="ITEMID" NameWidth="150" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <%-- 왼쪽: 작업지시 / 오른쪽 위: 공정 현황(작업이력) / 오른쪽 아래: 공정완성 실적 + 불량·비가동·작업자·소요자재 탭 --%>
    <Its:div runat="server" Type="SplitLeft" LeftWidthPc="28">
        <Its:grid runat="server" ID="grid_INS" />
    </Its:div>

    <Its:split runat="server" Type="Vertical" />

    <Its:div runat="server" Type="SplitRight">
        <Its:div runat="server" Type="SplitTop" TopHeightPc="35">
            <Its:grid runat="server" ID="grid_WORK" />
        </Its:div>

        <Its:split runat="server" Type="Horizon" />

        <Its:div runat="server" Type="SplitDown">
            <Its:div runat="server" Type="SplitLeft" LeftWidthPc="55">
                <Its:grid runat="server" ID="grid_RST" />
            </Its:div>

            <Its:split runat="server" Type="Vertical" />

            <Its:div runat="server" Type="SplitRight">
                <Its:tab runat="server" ID="tab1">
                    <Its:div runat="server" Type="SplitSingle" TabTitle="불량">
                        <Its:grid runat="server" ID="grid_BAD" />
                    </Its:div>
                    <Its:div runat="server" Type="SplitSingle" TabTitle="비가동">
                        <Its:grid runat="server" ID="grid_NON" />
                    </Its:div>
                    <Its:div runat="server" Type="SplitSingle" TabTitle="작업자">
                        <Its:grid runat="server" ID="grid_EMP" />
                    </Its:div>
                    <Its:div runat="server" Type="SplitSingle" TabTitle="소요자재">
                        <Its:grid runat="server" ID="grid_USE" />
                    </Its:div>
                </Its:tab>
            </Its:div>
        </Its:div>
    </Its:div>
</asp:Content>

<%-- POP --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="Server">
    <%-- 생산실적 삭제: 삭제 권한자(사용자ID관리 실적삭제권한)만, 사유 필수. 재고·ERP 는 프로시저가 되돌린다 --%>
    <Its:pop runat="server" Type="add" ID="pop1" Title="생산실적 삭제" Width="480" Height="170" AddBtnName="삭제">
        <Its:div runat="server" Type="SplitSingle" ID="pdiv1">
            <Its:text runat="server" Label="삭제 사유" ID="pop1_txt_DELREASON" Field="DELREASON" InputWidth="340" />
        </Its:div>
    </Its:pop>

    <%-- 생산실적 수정: 작업일·생산설비·양품수량 + 불량(코드별)·비가동 수기 수정. 양품 + 불량 = 기존 생산수량. 저장하면 재고·ERP 도 같이 변경 --%>
    <Its:pop runat="server" Type="add" ID="pop2" Title="생산실적 수정" Width="900" Height="580" AddBtnName="저장">
        <Its:div runat="server" Type="SplitTop" ID="pdiv2" TopHeightPc="32">
            <Its:date runat="server" Label="작업일" ID="pop2_date_WORKDATE" Field="NEWWORKDATE" />
            <Its:combo runat="server" Label="생산설비" ID="pop2_cmb_NEWEQMCD" Field="NEWEQMCD" GPCD="EQMCD_LINE" />
            <Its:newline runat="server" />
            <Its:num runat="server" Label="양품수량" ID="pop2_num_GOODQTY" Field="GOODQTY" DecimalPoint="0" InputWidth="112" />
            <Its:display runat="server" Label="불량수량" ID="pop2_dsp_BADQTY" />
            <Its:display runat="server" Label="생산수량" ID="pop2_dsp_SUMQTY" />
            <Its:newline runat="server" />
            <Its:button runat="server" Label="불량 신규" ID="pop2_btn_BAD_ADD" MarginLeft="10" MarginTop="3" />
            <Its:button runat="server" Label="불량 삭제" ID="pop2_btn_BAD_DEL" MarginLeft="5" MarginTop="3" />
            <Its:button runat="server" Label="비가동 신규" ID="pop2_btn_NON_ADD" MarginLeft="60" MarginTop="3" />
            <Its:button runat="server" Label="비가동 삭제" ID="pop2_btn_NON_DEL" MarginLeft="5" MarginTop="3" />
            <Its:newline runat="server" />
            <Its:label runat="server" Text="※ 불량을 고치면 양품수량이 자동으로 맞춰집니다. 비가동 시각은 yyyy-MM-dd HH:mm 형식입니다." MarginLeft="10" />
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false" />

        <Its:div runat="server" Type="SplitDown">
            <Its:div runat="server" Type="SplitLeft" LeftWidthPc="38">
                <Its:grid runat="server" ID="pop2_grid_BAD" />
            </Its:div>

            <Its:split runat="server" Type="Vertical" Resizeable="false" />

            <Its:div runat="server" Type="SplitRight">
                <Its:grid runat="server" ID="pop2_grid_NON" />
            </Its:div>
        </Its:div>
    </Its:pop>
</asp:Content>
