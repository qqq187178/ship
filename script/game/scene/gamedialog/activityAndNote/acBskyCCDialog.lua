-- 博士科研 传承界面
acBskyCCDialog=newSmallDialog:new()

function acBskyCCDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.leftVo=nil
    self.idx_lfet=0
    self.idx_right=0
    return nc
end

function acBskyCCDialog:dispose()
    G_setCache("acBskyCount", tostring(#acBskyVoApi:getAcVo().property))
    eventDispatcher:removeEventListener("acBsky_select",self.selectFun)
end

function acBskyCCDialog:initContent()
    self.tvW=self.conW*0.5-8
    local function selectFun(event, data)
        self.leftVo=data.vo
        self:refreshUI()
    end
    self.selectFun=selectFun
    eventDispatcher:addEventListener("acBsky_select",selectFun)

    G_addSp(self.contentBg, ccp(self.conW*0.5, self.conH), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1)})

    local function showReward()
        local rdTb=FormatItem(acBskyVoApi:getAcCfg().pool, true, true)
        G_showReward_new(self.layerNum, CCSizeMake(600, 600), nil, nil, {getlocal("ac_bsky_get_btn_rd_title")}, {rdTb}, getlocal("ac_jjhd_award"),nil,nil,true)
    end
    G_addSp(self.contentBg, ccp(self.conW-50, self.conH-50), "ac_bsky_rewardBtn.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=showReward, touchNum=22})

    G_addWrapLb(self.contentBg, ccp(80, self.conH-50), getlocal("ac_bsky_get_cc_desc"), 22, 400, {anchorCcp=ccp(0,0.5), lbType="center"})

    self:initLeft()
    self:initRight()
    self:initBtn()

    G_addScale9Sp(self.contentBg,ccp(0,self.conH-120),"newUI_bkg6.png",CCRect(0,0,0,0),CCSizeMake(self.conW, 999),{anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=6, opacity=0})
    G_addScale9Sp(self.contentBg,ccp(0,120),"newUI_bkg6.png",CCRect(0,0,0,0),CCSizeMake(self.conW, 999),{anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=6, opacity=0})
end

function acBskyCCDialog:initLeft()
    local bh=self.conH-120-120
    local bkg=G_addScale9Sp(self.contentBg,ccp(6,120),"newUI_bkg6.png",CCRect(0,0,0,0),CCSizeMake(self.tvW, bh),{anchorCcp=ccp(0,0)})

    local function callFun(cell,idx,cellH)
        self:leftTvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.leftTv = G_addTv(bkg, ccp(0,0), nil, CCSizeMake(self.tvW, bh), callFun, callFun2, bh+20, 1, {touchNum=4})
end

function acBskyCCDialog:initRight()
    self.oldLen=tonumber(G_getCache("acBskyCount"))
    local tvLen=#acBskyVoApi:getAcVo().property
    self.rightTvH=G_getLS(60,90)
    local bh=self.conH-120-120
    local bkg=G_addScale9Sp(self.contentBg,ccp(self.conW-6,120),"newUI_bkg6.png",CCRect(0,0,0,0),CCSizeMake(self.tvW, bh),{anchorCcp=ccp(1,0)})
    self.rightLb=G_addWrapLb(bkg,ccp(5, bh-30),getlocal("ac_bsky_get_cc_kc", {tvLen}),G_getLS(22,18),self.tvW-10,{anchorCcp=ccp(0,0.5), lbType="center", fColor=G_ColorBlue})

    local function getLenFun()
        local tvLen=#acBskyVoApi:getAcVo().property
        self.rightTvH=G_getLS(60,90)
        self.rightLb:setString(getlocal("ac_bsky_get_cc_kc", {tvLen}))
        return tvLen
    end
    local function callFun(cell,idx,cellH)
        self:rifhtTvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.rightTv = G_addTv(bkg, ccp(0,60), self.layerNum, CCSizeMake(self.tvW, bh-60-60), callFun, callFun2, self.rightTvH, tvLen, {touchNum=4, getLenFun=getLenFun})
    G_addWrapLb(bkg,ccp(5, 30),getlocal("ac_bsky_get_cc_btn_right_tips"),G_getLS(20,18),self.tvW-10,{anchorCcp=ccp(0,0.5), lbType="center"})
end

function acBskyCCDialog:leftTvHandler(cell,idx,cellH)
    if self.leftVo==nil then
        local function selectFun()
            armyUniformVoApi:showUniformSelectSD(self.layerNum + 1, self, {quality = acBskyVoApi:getAcCfg().quality, showType = 4})
        end
        G_addWrapLb(cell,ccp(5, cellH*0.5+3),getlocal("ac_bsky_get_cc_btn_select_tips"),G_getLS(22,18),self.tvW-10,{anchorCcp=ccp(0,0), lbType="center", fColor=G_ColorBlue})
        G_addBtn(cell, self.layerNum, ccp(self.tvW*0.5, cellH*0.5-3), getlocal("superEquip_select"), "newUI_btn5.png", "newUI_btn5.png", selectFun, {anchorCcp=ccp(0.5,1), touchNum=3})
    else
        local iconSp, iconBgSp = armyUniformVoApi:getIconSp(self.leftVo, {bg = 1})
        iconSp:setAnchorPoint(ccp(0.5, 1))
        iconSp:setPosition(self.tvW*0.5, cellH-25)
        cell:addChild(iconSp)
        
        local uniformCfg = armyUniformVoApi:getUniformCfg(self.leftVo.key)
        
        local nameLb = GetTTFLabelWrap(armyUniformVoApi:getUniformNameStr(self.leftVo, true), G_getLS(20, 16), CCSizeMake(400, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0.5, 1))
        nameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height - 10)
        nameLb:setColor(G_AccessoryColorTb[uniformCfg.quality])
        cell:addChild(nameLb)
        
        local powerLb = GetTTFLabelWrap(getlocal("alliance_boss_degree", {armyUniformVoApi:getUniformPower(self.leftVo)}), G_getLS(20, 16), CCSizeMake(nameLb:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
        powerLb:setAnchorPoint(ccp(0.5, 1))
        powerLb:setPosition(nameLb:getPositionX(), nameLb:getPositionY() - nameLb:getContentSize().height - 10)
        cell:addChild(powerLb)

        local py=G_getPy(powerLb)-G_getH(powerLb)-10
        local bkg=G_addScale9Sp(cell,ccp(0,py),"newUI_bkg9.png",CCRect(0,0,0,0),CCSizeMake(self.tvW, cellH-py),{anchorCcp=ccp(0,1), opacity=0})
        local bkgH=G_getH(bkg)
        G_addLb(bkg, ccp(5, bkgH-5), getlocal("armyUniform_randAtt"), G_getLS(22,18), {anchorCcp=ccp(0,1), fColor=G_ColorBlue})

        local function clkFun(a,b,tag)
            print(a,b,tag,"left")
            self.idx_lfet=tag
            self:refreshUI()
        end
        py=py-35
        local lllh=G_getLS(50,60)
        if self.leftVo.randAtt then
            for k, v in pairs(self.leftVo.randAtt) do
                local ckg=G_addScale9Sp(cell,ccp(0,py),"newUI_bkg9.png",CCRect(0,0,0,0),CCSizeMake(self.tvW, lllh),{anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=clkFun, touchNum=3,tag=k})
                local randAttNameStr, randAttValueStr = armyUniformVoApi:getRandAttUp(v[1], v[2], true)
                local color=armyUniformVoApi:getRandAttColor(v[1])
                G_addWrapLb(ckg, ccp(5,5), randAttNameStr..randAttValueStr, G_getLS(20,18), self.tvW-10, {anchorCcp=ccp(0,0), fColor=color})
                -- G_addLb(ckg, ccp(210,2), randAttValueStr, 20, {anchorCcp=ccp(0,0)})
                
                local markSp = armyUniformVoApi:getRandAttMarkSp(uniformCfg.position, v[1], v[2])
                if markSp then
                    markSp:setAnchorPoint(ccp(1,1))
                    markSp:setPosition(G_getW(ckg), G_getH(ckg)-3)
                    ckg:addChild(markSp, 2)
                end

                if self.idx_lfet==k then
                    G_addScale9Sp(cell,ccp(0,py),"ac_bsky_selectSp.png",CCRect(0,0,0,0),CCSizeMake(self.tvW, lllh),{anchorCcp=ccp(0,1), childNum=8})
                end
                
                py=py-lllh-2
            end
        end
    end
end

function acBskyCCDialog:rifhtTvHandler(cell,ixs,cellH)
    local len=#acBskyVoApi:getAcVo().property
    local idx=len-ixs
    local bh=self.rightTvH
    local function clkFun()
        if self.rightTv:getScrollEnable()==true and self.rightTv:getIsScrolled()==false then
            self.idx_right=idx
            print("a...", self.idx_right)
            self:refreshUI()
        end
    end
    local bkg=G_addScale9Sp(cell,ccp(2,bh-3),"newUI_bkg9.png",CCRect(0,0,0,0),CCSizeMake(self.tvW-2, bh-5),{anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=clkFun, touchNum=3})
    if idx>self.oldLen then
        G_addSp(bkg, ccp(0, bh), "ac_bsky_img1.png", {anchorCcp=ccp(0,1)})
        G_addLb(bkg, ccp(5, bh-15), getlocal("ac_bsky_get_cc_new"), 20, {anchorCcp=ccp(0,0.5)})
    else
        G_addSp(bkg, ccp(0, bh), "ac_bsky_img2.png", {anchorCcp=ccp(0,1)})
        G_addLb(bkg, ccp(5, bh-15), getlocal("ac_bsky_get_cc_jc"), 20, {anchorCcp=ccp(0,0.5)})
    end

    local info=acBskyVoApi:getAcVo().property[idx]
    local randAttNameStr, randAttValueStr = armyUniformVoApi:getRandAttUp(info[1], info[2], true)
    print("fjdslfjdslfjdslfjds", randAttNameStr, randAttValueStr, info[1], info[2])
    G_addWrapLb(bkg, ccp(5,5), randAttNameStr..randAttValueStr, G_getLS(20,18), self.tvW-10, {anchorCcp=ccp(0,0), fColor=G_ColorEquipOrange})

    if self.idx_right==idx then
        G_addScale9Sp(cell,ccp(0,bh),"ac_bsky_selectSp.png",CCRect(0,0,0,0),CCSizeMake(self.tvW, bh-2),{anchorCcp=ccp(0,1), childNum=8})
    end

    if info[4] and info[2]>=info[6] then
        local markSp = armyUniformVoApi:getRandAttMarkSp(nil, info[1], 9999)
        markSp:setAnchorPoint(ccp(1,1))
        markSp:setPosition(self.tvW, bh-2)
        bkg:addChild(markSp, 2)
    end
end

function acBskyCCDialog:initBtn()
    local function dhFun(a,b,tag)
        local function sendRequestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acBskyVoApi:updateData(sData.data.bsky)
                FormatItem2(sData.data.bsky.reward, true, true)
                self.idx_lfet=0
                self.idx_right=0
                self:refreshUI(true)
            end
        end
        local function callFun()
            socketHelper:bsky_exchange(self.idx_right, sendRequestCallBack)
        end
         smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("ac_bsky_get_dh_tips"),nil,self.layerNum+20,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end
    self.dhBtn=G_addBtn(self.contentBg, self.layerNum, ccp(self.conW*0.75, 20), getlocal("ac_bsky_get_cc_btn_dh"), "newUI_btn4.png", "newUI_btn4.png", dhFun, {anchorCcp=ccp(0.5,0), touchNum=22})
    self.dhBtn:setEnabled(self.idx_right>0 and (self.idx_lfet==0 or self.idx_right==0))

    local hasNum=playerVoApi:getGems()
    local costNum=acBskyVoApi:getAcCfg().inheritCost
    local function ccFun(a,b,tag)
        local function sendRequestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acBskyVoApi:updateData(sData.data.bsky)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                self.idx_right=0
                playerVoApi:setGems(playerVoApi:getGems()-costNum)
                self:refreshUI(true)
            end
        end
        local function callFun()
            local info=self.leftVo.randAtt[self.idx_lfet]
            socketHelper:bsky_inherit(self.idx_right, self.leftVo.id, self.idx_lfet, sendRequestCallBack)
        end
        G_checkGem(costNum,getlocal("ac_bsky_get_cc_start_tips",{costNum}),self.layerNum+1,callFun)
    end
    self.ccBtn=G_addBtn(self.contentBg, self.layerNum, ccp(self.conW*0.25, 20), getlocal("ac_bsky_get_cc_btn_cc"), "newUI_btn4.png", "newUI_btn4.png", ccFun, {anchorCcp=ccp(0.5,0), touchNum=23})
    self.ccBtn:setEnabled(self.idx_lfet>0 and self.idx_right>0)
    local lx=G_getW(self.ccBtn)*0.5-20
    local ly=G_getH(self.ccBtn)+15
    G_addSp(self.ccBtn, ccp(lx, ly), "IconGold.png", {anchorCcp=ccp(1,0.5), scale=0.8})
    G_addLb(self.ccBtn, ccp(lx+2, ly), costNum, 22, {anchorCcp=ccp(0,0.5), fColor=(hasNum<costNum and G_ColorRed)})
end

function acBskyCCDialog:refreshUI(noNeed)
    if self.leftVo then
        self.leftVo = armyUniformVoApi:getUniformVo(self.leftVo.id)
    end
    if self.leftTv then
        -- local recordPoint=self.leftTv:getRecordPoint()
        self.leftTv:reloadData()
        -- self.leftTv:recoverToRecordPoint(recordPoint)
    end
    if self.rightTv then
        local recordPoint=self.rightTv:getRecordPoint()
        self.rightTv:reloadData()
        if noNeed==nil then
            self.rightTv:recoverToRecordPoint(recordPoint)
        end
    end
    print("refresh.....", self.idx_lfet, self.idx_right)
    self.dhBtn:setEnabled(self.idx_right>0 and (self.idx_lfet==0 or self.idx_right==0))
    self.ccBtn:setEnabled(self.idx_lfet>0 and self.idx_right>0)
end


