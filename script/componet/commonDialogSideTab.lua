commonDialogSideTab=commonDialog:new()

function commonDialogSideTab:new()
    local nc={
        funckeys={
            -- {key="mrthlb",switch=1}, --switch=base.a2
            -- {key="gpsj",switch=base.gpsjSwitch},
            -- {key="dybjj",switch=base.dybjj},
        },
        acTab={},
        layerTab={},
        cellW=150,--标签的长宽
        cellH=160,
        allTabs={},
        funcNum=0,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function commonDialogSideTab:resetForbidLayer()
end

function commonDialogSideTab:initTableView()
    self.tabLb={}
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self:initfuncKeys()
    if self.tabTb ~= 0 then
        if self.openTab then
            for k, v in pairs(self.tabTb) do
                if v == self.openTab then
                    self:tabClick(k)
                end
            end
        else
            self:tabClick(1)
        end
    else

    end
end

function commonDialogSideTab:getAcNum()
    local picTb={}
    for k, v in pairs(self.funckeys) do
        if v.switch > 0 and v.switch <= base.serverTime and(v.lv==nil or v.lv<=playerVoApi:getPlayerLevel()) then
            table.insert(picTb, v.key)
        end
    end
    return #picTb
end

function commonDialogSideTab:initfuncKeys(doFun)
    local picTb={}
    local lvLimitMin=130

    for k, v in pairs(self.funckeys) do
        if v.switch > 0 and v.switch <= base.serverTime and(v.lv==nil or v.lv<=playerVoApi:getPlayerLevel()) then
            table.insert(picTb, v.key)
        end
        if v.switch > 0 and v.switch <= base.serverTime then
            if v.lv < lvLimitMin then
                lvLimitMin = v.lv
            end
        end
    end
    self.tabTb = picTb or 0
    self.funcNum = #picTb
    if doFun == nil then
        self:initNewSideTab(picTb)
    end
    return self.funcNum,lvLimitMin
end

function commonDialogSideTab:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if k==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
    end
    callBack()
end

function commonDialogSideTab:hideTabAll()
    if self then
        for k, v in pairs(self.layerTab) do
            v:setPosition(ccp(999333,0))
            v:setVisible(false)
        end
    end
end
function commonDialogSideTab:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function commonDialogSideTab:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if self.acTab[tabType]==nil then
        local tab
        if(self.tabTb[tabType]=="mrthlb")then
            tab=acMrthlbDialog:new()
        elseif (self.tabTb[tabType]=="gpsj") then
            tab=acGpsjDialog:new()
        elseif (self.tabTb[tabType]=="dybjj") then
            tab=acDybjjDialog:new()
        elseif (self.tabTb[tabType]=="tjlb") then
            tab=acTjlbDialog:new()
        elseif (self.tabTb[tabType]=="dljj") then
            tab=acDljjDialog:new()
        elseif (self.tabTb[tabType]=="techPlan") then
            tab=acTechPlanDialog:new()
        end
        self.acTab[tabType]=tab
        self.layerTab[tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self.layerTab[tabType],10)
    end

    for k, v in pairs(self.tabLb) do
        if k == tabType then
            v:setColor(G_tabTitleColorSelected)
        else
            v:setColor(G_tabTitleColorUnselected)
        end
    end

    for k, v in pairs(self.layerTab) do
        if k == tabType then
            v:setPosition(ccp(0,0))
            v:setVisible(true)
        else
            v:setPosition(ccp(999333,0))
            v:setVisible(false)
        end
    end

end

function commonDialogSideTab:tick()
    if self and self.bgLayer then
        for k, v in pairs(self.acTab) do
            if v:tick() then
                v:tick()
            end
        end
    end
end

function commonDialogSideTab:update()
    -- if self.acTab1 then
    --     self.acTab1:updateUI()
    -- end
    -- if self.acTab2 then
    --     self.acTab2:updateUI()
    -- end
end


function commonDialogSideTab:initNewSideTab(picTb)
    local tv
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return #picTb
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(self.cellW,self.cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            if picTb[idx+1] == "dljj" and acDljjVoApi:allDone() then
                return cell
            end

            local function clickTabBtn()
                if tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                    self:tabClick(idx+1)
                end
            end
            
            local tabBI = GetButtonItem("ffac_"..picTb[idx+1].."_off.png","ffac_"..picTb[idx+1].."_on.png","ffac_"..picTb[idx+1].."_on.png",clickTabBtn,menuItemTag,menuLabelText,labelsize,lbTag,labelType,flipX,flipY,true)
            local tabBtn=CCMenu:createWithItem(tabBI)
            tabBtn:setAnchorPoint(ccp(0.5,0.5))
            tabBtn:setPosition(ccp(self.cellW/2,self.cellH/2))
            self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-15)
            tabBtn:setTouchPriority(-(self.layerNum-1)*20-14)
            if picTb[idx+1] == "tjlb" then
                for i = 1, 2 do
                    local nums = acTjlbVoApi:getGiftInformation(tjlbCfg.cfg1.tabIndex[i])
                    if nums ~= nil and nums > 0 then 
                        --G_addSp(tabBI, ccp(tabBI:getContentSize().width - 15, 15), "newNumBg.png",{scale=1, tag = 101})
                        break
                    end
                end
            end
            if picTb[idx+1] == "dljj" then
                if acDljjVoApi:canReward() then
                    G_addSp(tabBI, ccp(tabBI:getContentSize().width - 15, tabBI:getContentSize().height - 15), "newNumBg.png",{scale=1, tag = 101})
                else
                    if tolua.cast(tabBI:getChildByTag(101), "CCSprite") ~= nil then
                        tabBI:getChildByTag(101):removeFromParentAndCleanup(true)
                    end
                end
            end

            if picTb[idx+1] == "techPlan" then
                if acTechPlanVoApi:canReward() then
                    G_addSp(tabBI, ccp(tabBI:getContentSize().width - 15, tabBI:getContentSize().height - 15), "newNumBg.png",{scale=1, tag = 101})
                else
                    if tolua.cast(tabBI:getChildByTag(101), "CCSprite") ~= nil then
                        tabBI:getChildByTag(101):removeFromParentAndCleanup(true)
                    end
                end
            end
            cell:addChild(tabBtn)
            table.insert(self.allTabs,tabBI)

            self.tabLb[idx+1] = G_addWrapLb(tabBI, ccp(G_getW(tabBI)/2,15), getlocal("activity_"..picTb[idx+1].."_title"), G_getLS(22,16), 140,{anchorCcp=ccp(0.5,0),lbType="center",fColor=G_tabTitleColorSelected})

            return cell
        elseif fn=="ccTouchBegan" then
            self.isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            self.isMoved=true
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,self.cellH),nil)
    tv:setAnchorPoint(ccp(0,1))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-15)
    tv:setPosition(ccp(0,G_getH(self.bgLayer)-235))
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv,1)
end

function commonDialogSideTab:checkredPoint()
    local canRewardNum = 0
    for i = 1, 2 do
        local nums = acTjlbVoApi:getGiftInformation(tjlbCfg.cfg1.tabIndex[i])
        if nums ~= nil and nums > 0 then 
            canRewardNum = canRewardNum+ 1
        end
    end
    if acDljjVoApi:canReward() then
        canRewardNum = canRewardNum + 1
    end
    if acTechPlanVoApi:canReward() then
        canRewardNum = canRewardNum + 1
    end
    if canRewardNum <= 0 then
        if self.allTabs == nil then
            return
        end
        for k, v  in pairs(self.allTabs) do
            if v:getChildByTag(101) ~= nil then
                if tolua.cast(v:getChildByTag(101), "CCSprite") ~= nil then
                    v:getChildByTag(101):removeFromParentAndCleanup(true)
                end
            end
        end
    end
end

function commonDialogSideTab:dispose()

    self.tabTb=nil
    self.allTabs=nil
    self=nil

end
