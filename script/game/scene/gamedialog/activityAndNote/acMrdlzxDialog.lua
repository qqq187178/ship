acMrdlzxDialog=commonDialog:new()

function acMrdlzxDialog:new(refreshCallFunc)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.refreshCallFunc=refreshCallFunc
    self.bgLayer = nil
    self.layerNum = nil
    G_ap("public/acMrdlzx/acMrdlzx")
    return nc
end 

function acMrdlzxDialog:initTableView()
    self.refreshCount=0
    self.myTime=base.serverTime
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.mrdlzx then
            acMrdlzxVoApi:updateData(sData.data.mrdlzx)
            
            self:initTitle()
        end
    end
    socketHelper:mrdlzx_refresh(realSwitchSubTab)
end

function acMrdlzxDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.nextSel = acMrdlzxVoApi:getCurNextSel(true)

    local vo=acMrdlzxVoApi:getAcVo()
    local cfg=acMrdlzxVoApi:returnCfg()

    -- info  活动Banner 时间和弹出信息
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local banner = CCSprite:create("public/acMrdlzx/ac_mrdlzx_banner.jpg")
    local uBkg = CCSprite:create("public/acMrdlzx/ac_mrdlzx_layer.jpg")
    local dBkg = CCSprite:create("public/acMrdlzx/ac_mrdlzx_bkg.jpg")
    local bottom = CCSprite:create("public/acDw2021/ac_dw21_bottom.jpg")
    if vo and vo.acCfg and vo.acCfg.version == 2 then
        banner = CCSprite:create("public/acWyjz/ac_frnd21_mrdlzx_Banner.jpg")
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    bottom:setAnchorPoint(ccp(0.5,0))
    bottom:setPosition(G_SW/2,0)
    bottom:setScale(G_SW/bottom:getContentSize().width)
    self.bgLayer:addChild(bottom)
    uBkg:setAnchorPoint(ccp(0.5,1))
    uBkg:setPosition(G_SW/2,0)
    uBkg:setScale(G_SW/uBkg:getContentSize().width)
    self.bgLayer:addChild(uBkg)
    dBkg:setAnchorPoint(ccp(0.5,1))
    dBkg:setPosition(G_SW/2,G_SH-80-300)
    dBkg:setScale(G_SW/dBkg:getContentSize().width)
    self.bgLayer:addChild(dBkg)
    banner:setAnchorPoint(ccp(0.5,1))
    banner:setPosition(G_SW/2,G_SH-80)
    banner:setScale(G_SW/banner:getContentSize().width)
    self.bgLayer:addChild(banner)
    

    G_addSp(dBkg, ccp(G_SW-50,G_getH(dBkg)-20), "ac_mrdlzx_title.png", {anchorCcp=ccp(1,1)})
    self.stampPic = G_addSp(dBkg, ccp(G_SW-20,G_getH(dBkg)-150), "ac_mrdlzx_stamp.png", {anchorCcp=ccp(1,1)})

    local timeLb1,timeLb2 = G_addAcTime(banner, vo.st, vo.acEt, ccp(G_getW(banner)/2, (G_getH(banner)-5)), {anchorCcp=ccp(0.5,1),type=1,fsize=G_getLS(20,14)})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    G_addInfoBtn(banner, self.layerNum, ccp(G_SW - 25, G_getH(banner)-25), 4, "ac_mrdlzx_info",{touchNum=5, scale=1,childNum=5})

    local lb1 = G_addLb(dBkg, ccp(20,G_getH(dBkg)-235), getlocal("ac_mrdlzx_lb1"), G_getLS(27,14), {anchorCcp=ccp(0,0)})
    lb1:setRotation(-10)
    local lb2 = G_addWrapLb(dBkg, ccp(G_getW(dBkg)-95,G_getH(dBkg)-100), getlocal("ac_mrdlzx_lb2"), G_getLS(27,14), 200,{anchorCcp=ccp(1,0),fColor=ccc3(123,92,37)})
    lb2:setRotation(7)
    self.rLb = G_addWrapLb(dBkg, ccp(G_getW(dBkg)-20,G_getH(dBkg)-110), getlocal("ac_mrdlzx_lb3"), G_getLS(25,14), 340,{anchorCcp=ccp(1,1),fColor=ccc3(194,205,209)})

    self:refreshUI()

end

function acMrdlzxDialog:refreshUI()
    local vo = acMrdlzxVoApi:getAcVo()
    local cfg=acMrdlzxVoApi:returnCfg()
    local curDay = vo.day
    local haveNext = true
    local canGet = true
    local curSel = acMrdlzxVoApi:getCurNextSel()
    --local nextSel = acMrdlzxVoApi:getCurNextSel(true)

    if vo.day == 7 then
        haveNext = false
    end
    if vo.s[curDay][2] == 0 then
        canGet = false
    end



    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg,9)

    local function boxFun(tag)
        acMrdlzxVoApi:showBoxReward(tag-1000,self.layerNum)
    end

    local boxY = G_SH-240
    local boxPos = {ccp(10,boxY),ccp(90,boxY-100),ccp(170,boxY),ccp(250,boxY-100),ccp(330,boxY),ccp(410,boxY-100),ccp(G_SW-10,G_SH-260)}
    for k, v in pairs(boxPos) do
        if k ~= 7 then
            local box = G_addBtn(self.UIBkg, self.layerNum, v, nil, "ac_mrdlzx_box.png", "ac_mrdlzx_box.png", boxFun, {anchorCcp=ccp(0,0.5),tag=1000+k})
            G_addLb(box, ccp(G_getW(box)/2,15), getlocal("ac_hhjj_lb1",{k}), G_getLS(20,14), {anchorCcp=ccp(0.5,1)})
            if k < curDay then
                G_addSp(box, ccp(G_getW(box)/2,G_getH(box)/2), "ac_mrdlzx_gotBox.png", {anchorCcp=ccp(0.5,0.5)})
            elseif k == curDay and canGet == false then
                G_addSp(box, ccp(G_getW(box)/2,G_getH(box)/2), "ac_mrdlzx_gotBox.png", {anchorCcp=ccp(0.5,0.5)})
            end
        else
            local box = G_addBtn(self.UIBkg, self.layerNum, v, nil, "ac_mrdlzx_fbox.png", "ac_mrdlzx_fbox.png", boxFun, {anchorCcp=ccp(1,0.5),tag=1000+k})
            G_addLb(box, ccp(G_getW(box)/2,25), getlocal("ac_hhjj_lb1",{k}), G_getLS(20,14), {anchorCcp=ccp(0.5,1)})
            if k == curDay and canGet == false then
                G_addSp(box, ccp(G_getW(box)/2,G_getH(box)/2), "ac_mrdlzx_gotBox.png", {anchorCcp=ccp(0.5,0.5)})
            end
        end
    end

    --展示当天奖励
    G_addItem(self.UIBkg, self.layerNum, ccp(120,G_SH-770), 100, FormatItem(cfg.dayRewardList[curDay][vo.s[curDay][1]])[1], {anchorCcp=ccp(0.5,0.5),isShowNum=true,touchNum=2,showFdj=true})

    --领取按钮
    local function getReward()
        self.getBtn:setEnabled(false)
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.mrdlzx then
                acMrdlzxVoApi:updateData(sData.data.mrdlzx)
                FormatItem2(sData.data.mrdlzx.reward,true,true)
                G_dadian2("ac_mrdlzx_get_"..curDay,1)
                self:updateUI()
            end
        end
        socketHelper:mrdlzx_getReward(realSwitchSubTab)
    end
    self.getBtn = G_addBtn(self.UIBkg, self.layerNum, ccp(50,10), getlocal("daily_scene_get"), "BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", getReward, {anchorCcp=ccp(0,0),enabled=canGet})

    --选择奖励
    local function selReward()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.mrdlzx then
                acMrdlzxVoApi:updateData(sData.data.mrdlzx)
                
                self:updateUI()
            end
        end
        socketHelper:mrdlzx_select(self.nextSel,realSwitchSubTab)
    end
    local function sel1()
        self.nextSel = 1
        self:updateUI()
        self.notice = 1
        --selReward()
    end
    local function sel2()
        self.nextSel = 2
        self:updateUI()
        self.notice = 2
        --selReward()
    end
    local function sel3()
        self.nextSel = 3
        self:updateUI()
        self.notice = 3
        --selReward()
    end
    if haveNext == true then
        local reward1 = G_addItem(self.UIBkg, self.layerNum, ccp(G_SW-240,G_SH-630), 100, FormatItem(cfg.dayRewardList[curDay+1].r1)[1], {anchorCcp=ccp(0.5,0.5),isShowNum=true,touchNum=2,showFdj=true})
        local reward2 = G_addItem(self.UIBkg, self.layerNum, ccp(G_SW-110,G_SH-690), 100, FormatItem(cfg.dayRewardList[curDay+1].r2)[1], {anchorCcp=ccp(0.5,0.5),isShowNum=true,touchNum=2,showFdj=true})
        local reward3 = G_addItem(self.UIBkg, self.layerNum, ccp(G_SW-220,G_SH-800), 100, FormatItem(cfg.dayRewardList[curDay+1].r3)[1], {anchorCcp=ccp(0.5,0.5),isShowNum=true,touchNum=2,showFdj=true})
        local checkBoxPic = {"ac_mrdlzx_check0.png","ac_mrdlzx_check0.png","ac_mrdlzx_check0.png"}
        checkBoxPic[self.nextSel] = "ac_mrdlzx_check1.png"
        G_addSp(reward1, ccp(G_getW(reward1)-10,10), checkBoxPic[1], {anchorCcp=ccp(0,1),layerNum=self.layerNum,callFun=sel1})
        G_addSp(reward2, ccp(G_getW(reward2)-10,10), checkBoxPic[2], {anchorCcp=ccp(0,1),layerNum=self.layerNum,callFun=sel2})
        G_addSp(reward3, ccp(G_getW(reward3)-20,0), checkBoxPic[3], {anchorCcp=ccp(0,1),layerNum=self.layerNum,callFun=sel3})
        --选择按钮
        local function selBtn()
            local nSel = "r1"
            if self.nextSel == 2 then
                nSel = "r2"
            elseif self.nextSel == 3 then
                nSel = "r3"
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),selReward,getlocal("dialog_title_prompt"),getlocal("ac_mrdlzx_lb4",{FormatItem(cfg.dayRewardList[curDay+1][nSel])[1].name}),nil,self.layerNum+1)
        end
        G_addBtn(self.UIBkg, self.layerNum, ccp(G_SW - 50,10), getlocal("ac_concharge_lab2"), "BtnOkSmall.png", "BtnOkSmall_Down.png", selBtn, {anchorCcp=ccp(1,0)})
    else
        self.stampPic:setOpacity(0)
        self.rLb:setVisible(false)
        G_addWrapLb(self.UIBkg, ccp(G_SW-20,G_SH-610), getlocal("ac_mrdlzx_lb6"), G_getLS(20,14), 300,{anchorCcp=ccp(1,1)})
    end
    
end

function acMrdlzxDialog:tick()
    if self.myTime~= nil and G_isToday(self.myTime) == false then
        if self.refreshCount < 5 then
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.mrdlzx then
                    acMrdlzxVoApi:updateData(sData.data.mrdlzx)
                    self:updateUI()
                    self.refreshCount = self.refreshCount + 1
                end
            end
            socketHelper:mrdlzx_refresh(realSwitchSubTab)
        end
    end
end

function acMrdlzxDialog:updateUI()
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
    local vo = acMrdlzxVoApi:getAcVo()
    if vo ~= nil then
        if acMrdlzxDialog:checkCanRefresh() == true then
            self:refreshUI()
        end
    end
end

function acMrdlzxDialog:close(hasAnim)
    local function close()
        self:close2(hasAnim)
    end
    if self.notice and self.notice ~= acMrdlzxVoApi:getCurNextSel(true) then
        local function save()
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.mrdlzx then
                    acMrdlzxVoApi:updateData(sData.data.mrdlzx)
                    self:updateUI()
                end
            end
            socketHelper:mrdlzx_select(self.notice,realSwitchSubTab)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),save,getlocal("dialog_title_prompt"),getlocal("ac_mrdlzx_hint1"),nil,self.layerNum+1,nil,nil,close)
    else
        self:close2(hasAnim)
    end
    
end

function acMrdlzxDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

    G_rp("public/acMrdlzx/acMrdlzx")
    G_rj("public/acMrdlzx/ac_mrdlzx_banner.jpg")
    G_rj("public/acMrdlzx/ac_mrdlzx_layer.jpg")
    G_rj("public/acMrdlzx/ac_mrdlzx_bkg.jpg")
    G_rj("public/acWyjz/ac_frnd21_mrdlzx_Banner.jpg")
    
end
