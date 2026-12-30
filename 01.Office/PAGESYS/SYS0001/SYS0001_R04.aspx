<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" 
    CodeFile="SYS0001_R04.aspx.cs" Inherits="SYS0001_R04" %>
<asp:Content ContentPlaceHolderID="CPH_HEAD" Runat="Server">
    <%--<link rel="stylesheet" type="text/css" href="SYS0101_R01.css" />--%>
    <script type="text/javascript" src="SYS0001_R04.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:text runat="server" Label="키워드" Field="KEYWORD" />
        <%-- 2026-12-30 권한 칸 설명 (체크한 뒤 저장해야 반영) --%>
        <Its:label runat="server" ID="lbl_AUTHHELP" MarginLeft="20" Text="※ 잠금여부: 체크하면 로그인할 수 없습니다. / 판정삭제권한: 부적합판정 후처리 완료 건 삭제·확정취소를 할 수 있습니다. / 실적삭제권한: 생산실적 관리에서 생산실적을 삭제할 수 있습니다. (체크 후 저장)" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" Runat="Server">
    <Its:div runat="server" Type="SplitSingle">
        <Its:grid runat="server" ID="grid1" />
    </Its:div>
</asp:Content>

<%-- POP --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="Server">
    <Its:pop runat="server" ID="pop1" Type="add" Title="사용자 등록" Width="470">
        <Its:div runat="server" Type="SplitSingle" ID="pdiv1">
            <Its:text runat="server" Label="사용자ID" Field="USERID" />
            <Its:find runat="server" Label="사원" Field="EMPCD"  GPCD="EMPCD" InputWidth="115" NameWidth="150"/>
            <Its:newline runat="server" />
            <Its:find runat="server" Label="거래처" Field="CUSTCD"  GPCD="CUSTCD_COMPANY" REF01="60" InputWidth="115" NameWidth="150"/>
            <Its:newline runat="server" />
            <Its:combo runat="server" Label="최초권한" Field="AUTCD" GPCD="AUTCD" />
            <Its:check runat="server" Label="잠금여부" Field="LOCKYN" MarginLeft="93" Value="F" />
            <Its:newline runat="server" />
            <Its:text runat="server" Label="비밀번호" Field="PASSWORD" Type="password" />
            <Its:text runat="server" Label="비밀번호확인" Field="CHPASSWORD" Type="password" LabelWidth ="96"/>
            <Its:newline runat="server" />
            <Its:text runat="server" Label="비고" Field="REMARK" InputWidth="320" />
        </Its:div>
    </Its:pop>
    <Its:pop runat="server" ID="pop2" Type="add" Title="비밀번호 변경" Width="250">
        <Its:div runat="server" Type="SplitSingle" ID="pdiv2">
            <Its:text runat="server" Label="변경비밀번호" Field="PASSWORD" Type="password" />
            <Its:text runat="server" Label="비밀번호확인" Field="CHPASSWORD" Type="password" />
        </Its:div>
    </Its:pop>
<%--    <Its:pop runat="server" ID="pop3" Title="그룹웨어 메일 계정관리" Width="270">
        <Its:div runat="server" Type="SplitSingle" ID="pdiv3">
            <Its:text runat="server" Label="사용자ID" Field="USERID" ReadOnly="true" InputWidth="160"/>
            <Its:text runat="server" Label="사원명" Field="EMPNM" ReadOnly="true" InputWidth="160"/>
            <Its:newline runat="server" />
            <Its:text runat="server" Label="메일계정" Field="MAILID" ID="MAILID" InputWidth="60"/>
            <Its:label runat="server" ID="MAILADDR" Text="" />
            <Its:newline runat="server" />
            <Its:button runat="server" Label="메일계정 생성" ID="CREATE_MAILID" Margin_Left="180px"/>
        </Its:div>
    </Its:pop>--%>
</asp:Content>