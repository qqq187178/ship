-- 活动 2023年端午节活动 阶段结束通知弹板
acLzjsResultShowDialog_CN_v3=commonDialog:new()

function acLzjsResultShowDialog_CN_v3:new(lastStageNum)
    local nc={
    }

    setmetatable(nc,self)
    self.__index=self
    nc.lastStageNum = lastStageNum
    return nc
end

function acLzjsResultShowDialog_CN_v3:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end

    self:initContent()
end

function acLzjsResultShowDialog_CN_v3:initContent()
    -- 点旁边关闭界面用的
    local function touchFunc()
        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    local botBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=touchFunc})
    -- 背景
    local contentBkg = G_addSp_noPlist(self.bgLayer, "public/acLzjs/ac_lzjs_resultBkg_v3.png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=3, scale=1, touchNum=2})
    local bH = G_getH(contentBkg)
    local numX = 323
    local numY = bH - 271
    -- 描述
    local topDescLb = G_addWrapLb(contentBkg, ccp(238,bH - 138), getlocal("ac_lzjs_lb_rewardSendTitle"), G_getLS(20, 18), 300, {anchorCcp=ccp(0, 0.5),lbType="center", childNum=1, fColor=ccc3(110,59,42)})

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
    local btnY = 125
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
    local btnSure ,btn,btnLabel= G_addBtn(contentBkg, self.layerNum, ccp(numX, btnY), getlocal("confirm"), "ac_lzjs_jsqr_v3.png", "ac_lzjs_jsqr_v3.png", sureFunc, {anchorCcp=ccp(0.5, 1), childNum=6, touchNum = 3})
    btnLabel:setColor(ccc3(110,59,42))
    btnLabel:setPositionY(btnLabel:getPositionY() + 5)
    -- 描述
    local descStr_bot = getlocal("ac_lzjs_lb_rewardSendDesc")
    local botDescLb = G_addWrapLb(contentBkg, ccp(G_getW(contentBkg)/2, btnY - 70), descStr_bot, G_getLS(20,18), G_SW-40, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=3})
end

function acLzjsResultShowDialog_CN_v3:dispose()
    G_rj("public/acLzjs/ac_lzjs_resultBkg_v3.png")

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end