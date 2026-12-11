<%-- TQM2001_S01: 품질관리 ▶ 부적합관리 ▷ 부적합 판정조회 --%>

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="TQM2001_S01.aspx.cs" Inherits="TQM2001_S01" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="TQM2001_S01.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" Runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:dateRange runat="server" Label="판정일자" ID="dr_JUDGEDATE" FieldFrom="SDATE" FieldTo="EDATE" />
        <Its:combo runat="server" Label="판정유형" ID="cmb_JUDGETP" Field="JUDGETP" GPCD="*JUDGETP" />
        <Its:combo runat="server" Label="후처리" ID="cmb_PROCYN" Field="PROCYN" GPCD="SELECT '전체', '' UNION SELECT '미처리', 'N' UNION SELECT '처리완료', 'Y'" />
        <Its:combo runat="server" Label="품목유형" ID="cmb_ITEMCG" Field="ITEMCG" GPCD="*DM100" />
        <Its:combo runat="server" Label="공장" ID="cmb_FACTORYCD" Field="FACTORYCD" GPCD="FACTORYCD" InputWidth="120"/>
        <Its:find runat="server" Label="품목" ID="find_ITEMID" Field="ITEMID" GPCD="ITEMID" NameWidth="150" />
        <%-- 2026-12-02 외주불량 확정: 외주불량창고 → 폐기창고 이동 + 자동 기타출고(불량폐기). 확정취소는 ERP 마감 전만 --%>
        <Its:button runat="server" Label="확정" ID="btn_CONFIRM" MarginLeft="20" BackColor="CustomButton2" />
        <Its:button runat="server" Label="확정취소" ID="btn_CANCEL" MarginLeft="10" BackColor="CustomButton3" />
        <Its:label runat="server" Text="확정대기" BackColorHex="#FFF2CC" Width="70" Align="center" MarginLeft="20"/>
        <Its:label runat="server" Text="폐기" BackColorHex="SkyBlue" Width="70" Align="center" MarginLeft="5"/>
        <Its:label runat="server" Text="양품이동" BackColorHex="#E2F0D9" Width="70" Align="center" MarginLeft="5"/>
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" Runat="Server">
    <Its:div runat="server" Type="SplitSingle">
        <Its:grid runat="server" ID="grid1" />
    </Its:div>
</asp:Content>

<%-- POP --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="server">
    <Its:pop runat="server" Type="add" ID="pop1" Title="외주불량 확정" Width="420" Height="170" AddBtnName="확정">
        <Its:div runat="server" Type="SplitSingle" ID="pdiv1">
            <Its:date runat="server" Label="확정일자" ID="pop1_date_CONFIRMDATE" Field="CONFIRMDATE" />
            <Its:newline runat="server" />
            <Its:find runat="server" Label="확정자" ID="pop1_find_EMPCD_CONFIRM" Field="EMPCD_CONFIRM" GPCD="EMPCD" InputWidth="80" NameWidth="160" />
        </Its:div>
    </Its:pop>

    <%-- 2026-12-11 확정취소: 권한자(사용자ID관리 판정삭제권한)만, 취소 사유 필수. 취소 이력은 TQMJUDGECFCAN 에 보관 --%>
    <Its:pop runat="server" Type="add" ID="pop2" Title="확정취소" Width="480" Height="170" AddBtnName="확정취소">
        <Its:div runat="server" Type="SplitSingle" ID="pdiv2">
            <Its:text runat="server" Label="취소 사유" ID="pop2_txt_CANCELREASON" Field="CANCELREASON" InputWidth="340" />
        </Its:div>
    </Its:pop>
</asp:Content>
