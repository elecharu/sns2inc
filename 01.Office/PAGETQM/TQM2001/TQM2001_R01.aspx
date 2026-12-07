<%-- TQM2001_R01: 품질관리 ▶ 부적합관리 ▷ 부적합 판정등록 --%>

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="TQM2001_R01.aspx.cs" Inherits="TQM2001_R01" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="TQM2001_R01.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" Runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:combo runat="server" Label="불량창고" ID="cmb_WARECD" Field="WARECD" GPCD="*WARECD_BAD" REF01="07" REF03="Y" />
        <Its:combo runat="server" Label="품목유형" ID="cmb_ITEMCG" Field="ITEMCG" GPCD="*DM100" />
        <Its:combo runat="server" Label="공장" ID="cmb_FACTORYCD" Field="FACTORYCD" GPCD="FACTORYCD" InputWidth="120"/>
        <Its:find runat="server" Label="품목" ID="find_ITEMID" Field="ITEMID" GPCD="ITEMID" NameWidth="150" />
        <Its:combo runat="server" Label="판정상태" ID="cmb_JUDGESTT" Field="JUDGESTT" GPCD="*JUDGESTT" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" Runat="Server">
    <%-- 위: 불량재고 / 아래: 판정 이력 (2026-11-26 좌우 → 상하, 2026-12-01 아래는 로트별 → 판정기간별) --%>
    <Its:div runat="server" Type="SplitTop" TopHeightPc="50">
        <Its:grid runat="server" ID="grid1" />
    </Its:div>

    <Its:split runat="server" Type="Horizon" />

    <Its:div runat="server" Type="SplitDown">
        <Its:div runat="server" Type="SplitTop">
            <Its:dateRange runat="server" Label="판정기간" ID="dr_JUDGEDATE" FieldFrom="JUDGEDATE" FieldTo="JUDGEEDATE" />
            <Its:button runat="server" Label="공정이동표 출력" ID="btn_PRINT_MOVE" BackColor="CustomButton2" MarginLeft="20"/>
        </Its:div>
        <Its:split runat="server" Type="Horizon" Resizeable="false" />
        <Its:div runat="server" Type="SplitDown">
            <Its:grid runat="server" ID="grid2" />
        </Its:div>
    </Its:div>
</asp:Content>

<%-- POP --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="server">
    <%-- 2026-12-07 후처리 완료 판정 삭제: 삭제 권한자(사용자ID관리 판정삭제권한)만, 사유 필수. 재고·ERP 기타출고는 프로시저가 되돌린다 --%>
    <Its:pop runat="server" Type="add" ID="pop1" Title="후처리 완료 판정 삭제" Width="480" Height="170" AddBtnName="삭제">
        <Its:div runat="server" Type="SplitSingle" ID="pdiv1">
            <Its:text runat="server" Label="삭제 사유" ID="pop1_txt_DELREASON" Field="DELREASON" InputWidth="340" />
        </Its:div>
    </Its:pop>
</asp:Content>
