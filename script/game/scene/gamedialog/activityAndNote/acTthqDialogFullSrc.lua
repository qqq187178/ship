acTthqDialog=commonDialog:new()

function acTthqDialog:new(layerNum,refreshCallFunc)
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.refreshCallFunc = refreshCallFunc

    self.layerNum = layerNum
    G_ap("public/acCND21_2/acCND21_2")
    G_ap("public/acNewUI")
    G_ap("public/acZzjx2V2/acZzjx2V2")
    G_addFlickerPlist()
    return nc
end 

function acTthqDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.tthq then
            acTthqVoApi:updateData(sData.data.tthq)
            self:initTitle()
        end
    end
    socketHelper:ac_tthq_refresh(realSwitchSubTab)
end

function acTthqDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setPosition(0,G_is5x(0,0))
    self.bgLayer:addChild(self.UIBkg,2)
    self.curDayCheckBox = nil

    local vo=acTthqVoApi:getAcVo()
    local cfg=vo.acCfg
    G_addSp(self.UIBkg, ccp(G_SW/2,G_SH-80), "ac_tthq_banner_v2.png", {anchorCcp=ccp(0.5,1)})
    G_addSp(self.UIBkg, ccp(G_SW/2,0), "ac_newBkg.jpg", {anchorCcp=ccp(0.5,0), childNum=1})
    local timebg=G_addScale9Sp(self.UIBkg, ccp(G_VisibleSizeWidth / 2, G_SH - 80), "ac_zzjx2_v2_grayBg.png", CCRect(1,1,1,1), CCSizeMake(G_VisibleSizeWidth , 65), {anchorCcp=ccp(0.5,1), childNum=2} )
    local timeLb1,timeLb2 =G_addAcTime(self.UIBkg, vo.st, vo.acEt, ccp(G_SW/2, G_SH - 90), {anchorCcp=ccp(0.5,1), type=1, fsize=22, childNum=3})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    G_addInfoBtn(self.UIBkg, self.layerNum+1, ccp(G_SW - 35, G_SH-110), 2, "ac_tthq_v2_info",{touchNum=9, scale=1, childNum=3})

    G_addLb(self.UIBkg, ccp(G_SW/2,G_SH-300+G_is5x(0,100)), getlocal("ac_tthq_desc_v2"), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})

    local rewardBgSpPos = {
        ccp(G_SW/2-160,G_SH-400+G_is5x(0,100)),
        ccp(G_SW/2+160,G_SH-400+G_is5x(0,100)),
        ccp(G_SW/2-160,G_SH-540+G_is5x(0,100)),
        ccp(G_SW/2+160,G_SH-540+G_is5x(0,100)),
        ccp(G_SW/2-160,G_SH-680+G_is5x(0,100)),
        ccp(G_SW/2+160,G_SH-680+G_is5x(0,100)),
        ccp(G_SW/2,G_SH-845+G_is5x(0,100)),
    }

    for k, v in pairs(cfg.giftList) do
        local posX = 5
        local picName = "ac_tthq_r_v2.png"
        if k == #cfg.giftList then
            picName = "ac_tthq_r7_v2.png"
        end
        local rewardBgSp = G_addSp(self.UIBkg, rewardBgSpPos[k], picName, {anchorCcp=ccp(0.5,0.5)})
        if k == #cfg.giftList then
            if k <= vo.p then
                G_addSp(rewardBgSp, ccp(G_getW(rewardBgSp)-20,G_getH(rewardBgSp)-6), "ac_tthq_checkbox1_v2.png", {anchorCcp=ccp(1,1)})
                G_addScale9Sp(rewardBgSp, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(rewardBgSp),G_getH(rewardBgSp)), {anchorCcp=ccp(0,0), childNum=100} )
            elseif k == vo.p +1 then
                local temp = G_addSp(rewardBgSp, ccp(G_getW(rewardBgSp)-20,G_getH(rewardBgSp)-6), "ac_tthq_checkbox0_v2.png", {anchorCcp=ccp(1,1)})
                temp:setVisible(self:checkCanReward())
            end
            posX = 125
            G_addLb(rewardBgSp, ccp(G_getW(rewardBgSp)/2,G_getH(rewardBgSp)-5), getlocal("ac_tthq_everyTimes",{k}), G_getLS(20,14), {anchorCcp=ccp(0.5,1)})
        else
            if k <= vo.p then
                G_addSp(rewardBgSp, ccp(G_getW(rewardBgSp)-3,G_getH(rewardBgSp)-3), "ac_tthq_checkbox1_v2.png", {anchorCcp=ccp(1,1)})
                G_addScale9Sp(rewardBgSp, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(rewardBgSp),G_getH(rewardBgSp)), {anchorCcp=ccp(0,0), childNum=100} )
            elseif k == vo.p +1 then
                local temp = G_addSp(rewardBgSp, ccp(G_getW(rewardBgSp)-3,G_getH(rewardBgSp)-3), "ac_tthq_checkbox0_v2.png", {anchorCcp=ccp(1,1)})
                temp:setVisible(self:checkCanReward())
            end
            G_addLb(rewardBgSp, ccp(10,G_getH(rewardBgSp)-5), getlocal("ac_tthq_everyTimes",{k}), G_getLS(20,14), {anchorCcp=ccp(0,1)})
        end
        local rewardTb = FormatItem(v.r,nil,true)
        for m, n in pairs(rewardTb) do
            local item = G_addItem(rewardBgSp, self.layerNum, ccp(posX,G_getH(rewardBgSp)-45), 60, n, {anchorCcp=ccp(0,1),isShowNum=true})
            posX = posX + 70
            if self:checkHasReward(k)==false then
                G_addRectFlicker2(rewardBgSp,0.8,0.8,v.flick[m],nil,ccp(item:getPositionX()+32,item:getPositionY()-32),nil)
            end
        end
    end

    local function btnFun()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function getCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acTthqVoApi:updateData(sData.data.tthq)
                self:updateUI()
                if sData.data.tthq.reward then
                    local rewardTb = FormatItem(sData.data.tthq.reward,nil,true)
                    for k,v in pairs(rewardTb) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
                    G_showRewardTip(rewardTb, true)
                end
                -- 领取几次  打点
                G_dadian2("tthq_rewardTimes_"..vo.p,1)
            end
        end 
        socketHelper:ac_tthq_get(getCallback)
    end

    G_addBtn(self.UIBkg, self.layerNum, ccp(G_SW/2,G_SH-955+G_is5x(0,100)), getlocal("newGiftsReward"), "newUI_lbtn2.png", "newUI_lbtn2.png", btnFun, {anchorCcp=ccp(0.5,0.5),enabled=self:checkCanReward()})

end

-- 今天是否可以领奖
function acTthqDialog:checkCanReward()
    local vo=acTthqVoApi:getAcVo()
    if vo.last<G_getWeeTs(base.serverTime) then
        return true
    else
        return false
    end
end

-- 是否已经领过奖励
function acTthqDialog:checkHasReward(dayIdx)
    local vo=acTthqVoApi:getAcVo()
    if vo.p>=dayIdx then
        return true
    else
        return false
    end
end

function acTthqDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == false then
        return
    end
    self:initTitle()
end

function acTthqDialog:dispose()
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
    G_rp("public/acCND21_2/acCND21_2")
    G_rp("public/acNewUI")
    G_removeFlickerPlist()
    self = nil
end
