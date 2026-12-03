-- 军团宴会 制作、捐献料理的弹板
acAllianceDinnerDonateDialog=commonDialog:new()

function acAllianceDinnerDonateDialog:new(fid, callFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    nc.callFunc = callFunc
    nc.fid=fid
    nc.materialNumTb={}
    return nc
end

function acAllianceDinnerDonateDialog:dispose()
    G_rj("public/acAllianceDinner/ac_ADinner_bkg3.png")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acAllianceDinnerDonateDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end

    -- 点旁边关闭界面用的
    local function touchFunc()
        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    local botBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=touchFunc})

    -- 装饰背景
    local decorationBg = G_addSp_noPlist(self.bgLayer, "public/acAllianceDinner/ac_ADinner_bkg3.png", ccp(0, G_SH - 290), {anchorCcp=ccp(0, 1), childNum=2})

    -- 一行描述
    G_addLb(decorationBg, ccp(G_getW(decorationBg)/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})

    -- 主体内容展示
    self:addMainContent()
end

function acAllianceDinnerDonateDialog:addMainContent()
    local showBgW = G_SW
    local showBgH = G_SH
    local contentBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(showBgW, showBgH), {anchorCcp=ccp(0.5, 1), childNum=3, opacity=0})
    self.contentBg = contentBg

    local foodNeedCfg = acAllianceDinnerVoApi:getDishCfg(self.fid)

    local foodInfo = FormatItem(foodNeedCfg.prop)[1]
    local foodNameStr = foodInfo.name
    local foodPic = acAllianceDinnerVoApi:getFoodPic(self.fid)
    local canCookNum = acAllianceDinnerVoApi:getMaxCookNum(self.fid) or 0
    local needMaterial = FormatItem(foodNeedCfg.r, nil, true)

    -- 菜的图片
    local dishSp = G_addSp(contentBg, ccp(410, G_SH-540), foodPic, {anchorCcp=ccp(0.5,0.5), scale=0.8, childNum=1})
    if self.fid == "f2" then
        dishSp:setScale(0.6)
    end
    self.dishSp = dishSp

    -- 料理当前数量
    local foodCount = acAllianceDinnerVoApi:getDoneFoodCount(self.fid)
    local countLb = G_addLb(contentBg, ccp(dishSp:getPositionX()+90, dishSp:getPositionY()-60), "x"..foodCount, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
    self.countLb = countLb
    -- 菜的名字
    local dishNameLb = G_addWrapLb(contentBg, ccp(414, G_SH-423), foodNameStr, G_getLS(24, 20), 205, {fColor=ccc3(20, 10, 13), anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center"})
    -- 烹饪按钮
    local function cookFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local canCookNum = acAllianceDinnerVoApi:getMaxCookNum(self.fid) or 0
        if canCookNum == nil or canCookNum <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_canNotCook"),28)
            do return end
        else
            local function reqCallBack()
                self:addCookEff()
            end
            acAllianceDinnerVoApi:cookFood(self.fid, reqCallBack, canCookNum) 
        end
    end
    local btnCook = G_addSp(contentBg, ccp(G_SW-70, G_SH-565), "ac_ADinner_cooking.png", {anchorCcp=ccp(1, 1), childNum=1, touchNum=3, layerNum=self.layerNum, callFun=cookFunc})
    self.effMakeSp = G_addOneEff(btnCook, getCenterPoint(btnCook), 9, "ac_aDinner_foodMakeEff_", {startIdx=0,delay=0.1, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5)})
    self.effMakeSp:setOpacity((canCookNum and canCookNum > 0) and 255 or 0)

    -- 需要的材料
    local iconBeginX = 270
    local iconSize = 80
    local iconInterval = 20
    local iconY = btnCook:getPositionY() - G_getH(btnCook) - 55
    for k, v in pairs(needMaterial) do
        local itemIcon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
        itemIcon:setAnchorPoint(ccp(0, 0.5))
        itemIcon:setPosition(ccp(iconBeginX + (k-1)*(iconSize + iconInterval), iconY))
        contentBg:addChild(itemIcon, 2)

        local ownNum = acAllianceDinnerVoApi:getAcItemNum(v.type, v.key) -- 拥有材料的数量
        local needNum = v.num
        local numLb=GetTTFLabel(ownNum.."/"..needNum,20/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(itemIcon:getContentSize().width-5, 2)
        if ownNum < needNum then
            numLb:setColor(G_ColorRed)
        end
        itemIcon:addChild(numLb)

        table.insert(self.materialNumTb, {lb=numLb, prop=v})
    end

    -- 按钮
    local btnY = G_SH-770
    -- 捐献
    local function donateFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 没有可以捐献的菜
        local maxDishNum, getLimit = acAllianceDinnerVoApi:getMaxDonateNum(self.fid)
        if getLimit == true then -- 今天这个料理的捐献任务已经完成了
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_getDonateLimit", {foodNameStr}),28)
            do return end
        end
        
        if maxDishNum <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_noEnoughFood", {foodNameStr}),28)
            do return end
        end

        self:donateFoodFunc(maxDishNum, foodInfo)
    end
    local btnDonate, donateMenu = G_addBtn(contentBg, self.layerNum, ccp(335, btnY), "", "newUI_btn4.png", "newUI_btn4.png", donateFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=3})
    btnDonate:setScaleX(120/G_getW(btnDonate))
    local lbDonate = G_addLb(contentBg, ccp(donateMenu:getPositionX(), btnY), getlocal("activity_ADinner_lb_donate"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})

    -- 军团交流
    local function contactFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 没军团无法捐献
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if selfAlliance == nil then -- 没军团
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),28)
            do return end
        end

        -- 军团交流的弹板
        local function closeCallFunc()
            self:updateUI()
        end
        acAllianceDinnerVoApi:showGiveOrReceiveSD(self.fid, self.layerNum+1, closeCallFunc)
    end
    local btnContact, contactMenu = G_addBtn(contentBg, self.layerNum, ccp(498, btnY), "", "newUI_btn5.png", "newUI_btn5.png", contactFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=3})
    btnContact:setScaleX(120/G_getW(btnContact))
    local lbContact = G_addLb(contentBg, ccp(contactMenu:getPositionX(), btnY), getlocal("activity_ADinner_lb_btnContact"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
end

-- 刷新界面
function acAllianceDinnerDonateDialog:refreshMainContent()
    -- 菜的数量
    if self.countLb and tolua.cast(self.countLb, "CCLabelTTF") then
        local foodCount = acAllianceDinnerVoApi:getDoneFoodCount(self.fid)
        self.countLb:setString("x"..foodCount)
    end

    -- 烹饪提示特效
    if self.effMakeSp and tolua.cast(self.effMakeSp, "CCSprite") then
        local canCookNum = acAllianceDinnerVoApi:getMaxCookNum(self.fid) or 0
        self.effMakeSp:setOpacity((canCookNum and canCookNum > 0) and 255 or 0)
    end

    -- 材料数量更新
    for k, v in pairs(self.materialNumTb) do
        local numLabel = v.lb
        local propSingle = v.prop
        if propSingle and numLabel and tolua.cast(numLabel, "CCLabelTTF") then
            local ownNum = acAllianceDinnerVoApi:getAcItemNum(propSingle.type, propSingle.key) -- 拥有材料的数量
            local needNum = propSingle.num
            numLabel:setString(ownNum.."/"..needNum)

            if ownNum < needNum then
                numLabel:setColor(G_ColorRed)
            end
        end
    end
end

--烹饪特效
function acAllianceDinnerDonateDialog:addCookEff()
    -- 烹饪特效
    local function effEnd()
        -- 奖励提示
        local fCfg = acAllianceDinnerVoApi:getDishCfg(self.fid)
        local rInfo = fCfg.prop
        FormatItem2(rInfo, false, true)
        self:updateUI()
    end
    local effSp = G_addOneEff(self.contentBg, ccp(self.dishSp:getPositionX(), self.dishSp:getPositionY()), 9, "ac_aDinner_cookEff_", {startIdx=0, isOne=true,delay=0.1, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), callBack=effEnd})
    effSp:setScale(2.4)
end

-- 选择捐赠数量
function acAllianceDinnerDonateDialog:donateFoodFunc(curDishNum, item)
    local function selectCallBack(selectNum)
        -- 没军团无法捐献
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if selfAlliance == nil then -- 没军团
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),28)
            do return end
        end

        local function reqCallBack()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwarteam_donate_success"),28)
            self:updateUI()
        end
        acAllianceDinnerVoApi:donateFood(self.fid, reqCallBack, selectNum)
    end

    local params = {} -- newSmall的基础参数
    params.layerNum = self.layerNum + 1
    params.titleStr = getlocal("tender_select_num_title")
    params.width = 540
    params.height = 430
    params.jpgBg = true

    params.dataTb = {} -- newSmall的特殊处理参数
    params.dataTb.selectCallBack = selectCallBack
    params.dataTb.item = item
    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("activity_ADinner_lb_donate")}
    params.dataTb.selectMax = curDishNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    G_showSelectNumNewSD(params)
end

function acAllianceDinnerDonateDialog:updateUI()
    if self:checkCanRefresh() == true then
        self:refreshMainContent()
    end
end