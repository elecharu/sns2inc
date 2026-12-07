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
        <Its:combo runat="server" Label="재작업상태" ID="cmb_REWORKSTT" Field="REWORKSTT" GPCD="*REWORKSTT" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" Runat="Server">
    <%-- 위: 불량재고 / 아래: 판정 이력 (2026-11-26 좌우 → 상하, 2026-12-01 아래는 로트별 → 판정기간별) --%>
    <Its:div runat="server" Type="SplitTop" TopHeightPc="50">
        <%-- 2026-12-07 재작업 지정·지정 취소 (판정이력은 만들지 않고 재작업 대상으로 표시만) --%>
        <Its:div runat="server" Type="SplitTop">
            <Its:button runat="server" Label="재작업 지정" ID="btn_REWORK" BackColor="CustomButton2" />
            <Its:button runat="server" Label="지정 취소" ID="btn_REWORK_CANCEL" BackColor="CustomButton2" MarginLeft="10"/>
        </Its:div>
        <Its:split runat="server" Type="Horizon" Resizeable="false" />
        <Its:div runat="server" Type="SplitDown">
            <Its:grid runat="server" ID="grid1" />
        </Its:div>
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

    <%-- 2026-12-07 재작업 지정: 지정일자·지정자·재작업 내용 + 로트별 재작업수량 (기본 = 미판정수량) --%>
    <Its:pop runat="server" Type="common" ID="pop2" Title="재작업 지정" Width="760" Height="430">
        <Its:div runat="server" Type="SplitTop" TopHeightPc="22" ID="pdiv2">
            <Its:date runat="server" Label="지정일자" ID="pop2_date_REWORKDATE" Field="REWORKDATE" LabelWidth="80" />
            <Its:find runat="server" Label="지정자" ID="pop2_find_EMPCD" Field="EMPCD" GPCD="EMPCD" LabelWidth="60" InputWidth="80" NameWidth="140" />
            <Its:button runat="server" Label="지정" ID="btn_REWORK_SAVE" BackColor="CustomButton2" MarginLeft="20"/>
            <Its:text runat="server" Label="재작업 내용" ID="pop2_txt_REWORKDESC" Field="REWORKDESC" LabelWidth="80" InputWidth="600" />
        </Its:div>
        <Its:split runat="server" Type="Horizon" Resizeable="false" />
        <Its:div runat="server" Type="SplitDown">
            <Its:grid runat="server" ID="grid3" />
        </Its:div>
    </Its:pop>
</asp:Content>
