acFtyxDialog=commonDialog:new()

function acFtyxDialog:new()
    local nc = {
        layerTab1 = nil,
        layerTab2 = nil,
        layerTab3 = nil,
        layerTab4 = nil,
        
        rtTab1 = nil,
        rtTab2 = nil,
        rtTab3 = nil,
        rtTab4 = nil,
    }
    setmetatable(nc, self)
	self.__index=self
    nc.btnLayerNum = 10
    nc.tabDisplayType = "ftyx"
    nc.titleSize = 20
    G_ap("public/acTjlb/acTjlb")    --购买按钮
    G_ap("public/acZjbp/acZjbp")    --排行底图
    G_ap("public/acFtyx/acFtyx1")
    G_ap("public/acFtyx/acFtyx2")
    G_ap("public/acFtyx/acFtyxEffect1")
    G_ap("public/acFtyx/acFtyxEffect2")
    G_ap("public/acFtyx/acFtyxEffect3")
    G_ap("public/acYjxd/acYjxd1")  -- 排行图标
    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/acJszlg/acJszlgEff")       --任务宝箱特效
    G_ap("public/acJszlg/acJszlgImages")
    G_ap("public/acJtzdy/acJtzdyImage")     --排行奖励预览资源
	return nc
end	

function acFtyxDialog:initBg()
    self.panelLineBg:setVisible(false)
    local xxBkg =CCSprite:create("public/acFtyx/ac_ftyx_bg.jpg")
    xxBkg:setAnchorPoint(ccp(0,1))
    xxBkg:setPosition(0,G_SH- 79)
    self.bgLayer:addChild(xxBkg)
    self.bkg = xxBkg
    local bkgEffect = G_addOneEff(xxBkg, ccp(G_SW / 2,G_getH(xxBkg) - 420), 9, "ac_ftyx_eff_bg_", {delay = 0.1, childNum=3, startIdx = 0,scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE}})


    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,18))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(330,G_SH - 147))
    self.bgLayer:addChild(timeTips,2)

    local vo= acFtyxVoApi:getAcVo()
    self.vo= acFtyxVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et - 86400)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,18))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(330, G_SH - 167))
    self.bgLayer:addChild(timeLabel,2)
    self.timeLabel = timeLabel

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setTouchPriority(-(50-1)*20-100)
    local rect=CCSizeMake(G_SW,G_VisibleSizeHeight-180)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg
    local maskLb=GetTTFLabel(getlocal("activity_over"),30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
    touchDialogBg:addChild(maskLb)
    self:setMask()


    local num = 5
    local strKeyTb = {
        getlocal("ac_ftyx_info_des1"),
        getlocal("ac_ftyx_info_des2",{vo.acCfg.addGems}),
        getlocal("ac_ftyx_info_des3"),
        getlocal("ac_ftyx_info_des4",{vo.acCfg.drawScore,vo.acCfg.rankLimit}),
        getlocal("ac_ftyx_info_des5"),
    }
    if self.vo.acCfg.funcOpen == 0 then
        table.remove(strKeyTb,5)
        num = 4
    end
    local paramTb = {
        -- [2] = {vo.acCfg.addGems},
        -- [4] = {vo.acCfg.drawScore,vo.acCfg.rankLimit}
    }
    local tb = {paramTb = paramTb, anchorCcp = ccp(0.5, 0.5),strKeyTb = strKeyTb}
    G_addInfoBtn(self.bgLayer, self.layerNum + 2, ccp(G_SW - 37, G_SH-166), num, "ac_ftyx_info_des",tb)
end

function acFtyxDialog:resetTab()
    local offsetx = 162 / 2
    local width = 162
    local scale = 1
    local size = SizeOfTable(self.allTabs)
    if size == 3 then
        scale = 1.3
        width = width * scale
        offsetx = width / 2
    end
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        local lb = tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
        lb:setPositionY(G_getH(tabBtnItem) / 2 + 14)
        lb:setColor(ccc3(255,255,255))
        lb:setScaleX(1 -(scale - 1))
        tabBtnItem:setPosition((k -1) * width + offsetx,G_SH - 120)
        tabBtnItem:setScaleX(scale)
        if k == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        local tipSp=tabBtnItem:getChildByTag(996996)
        if tipSp~=nil then
            tipSp:setPosition(tabBtnItem:getContentSize().width - 20,tabBtnItem:getContentSize().height-15)
        end
    end
    self.selectedTabIndex = 0
end

function acFtyxDialog:tick()
    local vo=acFtyxVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
        self:setMask()
    end
end

function acFtyxDialog:setMask()
    local size = SizeOfTable(self.allTabs)
    if acFtyxVoApi:acIsStop()==true and self.selectedTabIndex ~= (size-1) then
        self.touchDialogBg:setVisible(true)
        self.touchDialogBg:setPosition(ccp(0,0))
    else
        self.touchDialogBg:setVisible(false)
        self.touchDialogBg:setPosition(ccp(9999,0))
    end
end

function acFtyxDialog:initTableView()
    local function reqCallFunc()
        self:tabClick(0)
    end
    acFtyxVoApi:getFtyxData(reqCallFunc)
end

function acFtyxDialog:tabClick(idx, isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(ccc3(255,255,255))
        end
    end
    callBack()
    self:refreshRedPoint()
end

function acFtyxDialog:refreshRedPoint()
    for k,v in pairs(self.allTabs) do
        if acFtyxVoApi:acIsStop()==false then
            if self.vo.acCfg.funcOpen == 1 then  --开启了飞艇重生页签
                if k == 3 then  --强化任务红点
                    local able,sub = acFtyxVoApi:taskCanReward()
                    self:setNewIconTipVisibleByIdx(able,k)
                end
            end
            if k == 2 then  --直购红点
                local able ,sub= acFtyxVoApi:giftCanReward()
                self:setNewIconTipVisibleByIdx(able,k)
            end
        end
    end
end

function acFtyxDialog:getDataByIdx(tabType)
    if tabType == nil then
        tabType = 1
    end
    local function reqCallFunc(rankInfo)
        self:switchTab(tabType)
    end
    local size = SizeOfTable(self.allTabs)  --排行榜在最后一位
    if size == tabType then
        acFtyxVoApi:getFtyxRankData(reqCallFunc)
    else
        reqCallFunc()
    end
end

function acFtyxDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    local vo= acFtyxVoApi:getAcVo()
    local arr = {
        acFtyxTab1,  --抽奖
        acFtyxTab3,  --直购
        acFtyxTab2,  --飞艇重生   --根据配置走  有可能没这个页签
        acFtyxTab4,  --排行
    }
    if vo.acCfg.funcOpen == 0 then
        table.remove(arr,3)
    end
    if self["rtTab"..tabType] == nil then
        local tab
        if(tabType == 1)then
            tab = arr[tabType]:new()
        elseif(tabType == 2)then
            tab = arr[tabType]:new()
        elseif(tabType == 3)then
            tab = arr[tabType]:new()
        elseif(tabType == 4)then
            tab = arr[tabType]:new()
        end
        self["rtTab"..tabType] = tab
        self["layerTab"..tabType] = tab:init(self.layerNum, self)
        self.bgLayer:addChild(self["layerTab"..tabType], 1)
    end
    for i = 1, #self.allTabs do
        if(i == tabType)then
            if(self["layerTab"..i] ~= nil)then
                self["layerTab"..i]:setPosition(ccp(0, 0))
                self["layerTab"..i]:setVisible(true)
                if self["rtTab"..tabType].updateUI then
                    self["rtTab"..tabType]:updateUI()
                end
            end
        else
            if(self["layerTab"..i] ~= nil)then
                self["layerTab"..i]:setPosition(ccp(999333, 0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
    local size = SizeOfTable(self.allTabs)
    self.bkg:setVisible(tabType ~= size)
    if tabType == size then        --查看榜单时间
        local timeStr=activityVoApi:getActivityTimeStr(vo.et - 86400,vo.et)
        self.timeLabel:setString(timeStr)
    else
        local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et - 86400)
        self.timeLabel:setString(timeStr)
    end
    self:setMask()
end

function acFtyxDialog:dispose()
    G_rp("public/acTjlb/acTjlb")    --购买按钮
    G_rp("public/acZjbp/acZjbp")
    G_rp("public/acYjxd/acYjxd1")
    G_rp("public/acFtyx/acFtyx1")
    G_rp("public/acFtyx/acFtyx2")
    G_rj("public/acFtyx/ac_ftyx_bg.jpg")
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/acJszlg/acJszlgEff")
    G_rp("public/acJszlg/acJszlgImages")
    G_rp("public/acJtzdy/acJtzdyImage")     --排行奖励预览资源
    G_rp("public/acFtyx/acFtyxEffect1")
    G_rp("public/acFtyx/acFtyxEffect2")
    G_rp("public/acFtyx/acFtyxEffect3")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
