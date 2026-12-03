-- 活动 2022年端午节活动 阶段结束通知弹板
acLzjsResultShowDialog_CN=commonDialog:new()

function acLzjsResultShowDialog_CN:new(lastStageNum)
    local nc={
    }

    setmetatable(nc,self)
    self.__index=self

    nc.lastStageNum = lastStageNum

    return nc
end

function acLzjsResultShowDialog_CN:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end

    self:initContent()
end

function acLzjsResultShowDialog_CN:initContent()
    -- 点旁边关闭界面用的
    local function touchFunc()
        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    local botBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=touchFunc})
    
    -- 背景
    local contentBkg = G_addSp_noPlist(self.bgLayer, "public/acLzjs/ac_lzjs_resultBkg.png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=3, scale=1, touchNum=2})

    -- 动画
    local effSp1 = G_addOneEff(contentBkg, ccp(145, G_getH(contentBkg)-180), 9, "ac_lzjs_resultEff1_",{delay=0.1,isblend=false,anchorCcp=ccp(0, 0),childNum=4, scale=2.0})
    local effSp2 = G_addOneEff(contentBkg, ccp(130, 50), 9, "ac_lzjs_resultEff2_",{delay=0.1,isblend=false,anchorCcp=ccp(0, 0),childNum=4, scale=2.0})
    -- 标题
    local leftTitleBg = G_addSp(contentBkg, ccp(172, G_getH(contentBkg)-395), "ac_lzjs_leftTitleBg.png", {anchorCcp=ccp(0.5, 0), childNum=5})
    local titleStr = getlocal("ac_lzjs_lb_stageOver"..self.lastStageNum)
    local titleLb = G_addWrapLb(leftTitleBg, ccp(164, G_getH(leftTitleBg)-185), titleStr, G_getLS(24, 22), 30, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=3, fColor=ccc3(243,209,92)})
    
    local numX = 355
    local numY = 270
    -- 描述
    local titleBg = G_addSp(contentBkg, ccp(numX, G_getH(contentBkg)-138), "ac_lzjs_txtBg.png", {anchorCcp=ccp(0.5, 0), childNum=5})
    local topDescLb = G_addWrapLb(titleBg, getCenterPoint(titleBg), getlocal("ac_lzjs_lb_rewardSendTitle"), G_getLS(20, 18), 225, {anchorCcp=ccp(0.5, 0.5),lbType="center", childNum=1, fColor=ccc3(248,245,211)})

    local rankNum = acLzjsVoApi:getSelfAllianceRankNum(self.lastStageNum)
    if rankNum then
        if(rankNum < 4)then
            G_addSp(contentBkg, ccp(numX, numY), "common_rank"..rankNum.."Icon.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
        else
            local tempPic = G_addSp(contentBkg, ccp(numX, numY), "common_rank4Icon.png", {anchorCcp=ccp(0.5,0.5)})
            G_addLb(tempPic, getCenterPoint(tempPic), rankNum, 20, {anchorCcp=ccp(0.5,0.5)})
        end
    else -- 未上榜
        G_addLb(contentBkg, ccp(numX, numY), getlocal("dimensionalWar_out_of_rank"), 20, {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=ccc3(0,0,0)})
    end

    -- 确定按钮
    local btnY = 90
    local function sureFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:close()
    end
    local btnSure = G_addBtn(contentBkg, self.layerNum, ccp(numX, btnY), getlocal("confirm"), "newUI_btn1.png", "newUI_btn1.png", sureFunc, {anchorCcp=ccp(0.5, 1), childNum=6, touchNum = 3})

    -- 描述
    local descStr_bot = getlocal("ac_lzjs_lb_rewardSendDesc")
    local botDescLb = G_addWrapLb(contentBkg, ccp(G_getW(contentBkg)/2, btnY - 70), descStr_bot, G_getLS(20,18), G_SW-40, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=3})

    -- 装饰的图标
    G_addSp(contentBkg, ccp(G_getW(contentBkg)-60, 180), "ac_lzjs_propBuyEnter_v1.png", {anchorCcp=ccp(1, 1), childNum=5, scale=2.0})
end

function acLzjsResultShowDialog_CN:dispose()
    G_rj("public/acLzjs/ac_lzjs_resultBkg.png")

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end