-- 战争飞艇 强化
warAirShipStrengDialog=commonDialog:new()

function warAirShipStrengDialog:new(callFun,layerNum,gotTabIdx,curPage)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.callFun=callFun

    self.titleSize=22
    self.tab1 = nil
    self.tabLayer1 = nil
    self.tab2 = nil
    self.tabLayer2 = nil
    self.tab3 = nil
    self.tabLayer3 = nil
    self.gotTabIdx=gotTabIdx

    local curUseShipId=warAirShipVoApi:getCurUseShipId()
    local pageIdx=tonumber(RemoveFirstChar(curUseShipId))
    self.curPage=curPage or pageIdx

    local len=warAirShipVoApi:getShipNum()
    G_ap("public/warAirShip/warAirShip", 1, true)
    G_ap("public/warAirShip/warAirShip_streng", 1, true)
    G_ap("public/warAirShip/warAirShip_techTree", 1, true)
    G_ap("public/warAirShip/warAirShip_techIcon", 1)

    return nc
end

function warAirShipStrengDialog:getTabBtnPic(tabNum,tabIdx)
    local picName="warAirShip_tabBtn"..tabIdx..tabIdx..".png"
    local picNameDown="warAirShip_tabBtn"..tabIdx..".png"
    return picName,picNameDown
end

function warAirShipStrengDialog:resetTab()
    local index=0
    local btnY=self.bgSize.height-self.allTabs[1]:getContentSize().height/2-128
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         local btnLb=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")

        --  local btnLbX = 35 + (G_getW(tabBtnItem) - 35)/2
        local btnLbX = G_getW(tabBtnItem)/2
         local btnLbY = G_getPy(btnLb)+6
         if G_isLongLanguage() == true then
            local oldFontSize = btnLb:getFontSize()
            btnLb:setFontSize(oldFontSize - 4)
            btnLbX = G_getW(tabBtnItem)/2 + 14
         end
         btnLb:setPosition(btnLbX, btnLbY)

         if index==0 then
         tabBtnItem:setPosition(320-158, btnY)
         elseif index==1 then
         tabBtnItem:setPosition(320, btnY)

         elseif index==2 then
         tabBtnItem:setPosition(320+158, btnY)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function warAirShipStrengDialog:initTableView()
    -- 引导下一步
    if (otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==130)then
        otherGuideMgr:toNextStep(131)
        self.gotTabIdx=1
        self.curPage=2
    end

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self:initBtnList()
    self:tabClick(self.gotTabIdx or 0)

    -- 玩法说明 i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-30, G_SH-145), 9, "airship_strengthen_info", {scale=1})

    local function refreshListener(event,data)
        self:updateQDLb()
    end
    -- 监听掠夺事件
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("airship.refresh.qd",refreshListener)

end

--点击tab页签 idx:索引
function warAirShipStrengDialog:tabClick(idx)
    local function refreshFun(isClose)
        if isClose==true then
            self:close()
        else
            self:refreshSome()
        end
    end
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx          
         else
            v:setEnabled(true)
         end
    end
    
    if idx==1 then

        if self.tabLayer2==nil then
            self.tab2=warAirShipStrengTab2:new(self.curShipInfo)
            self.tabLayer2=self.tab2:init(self, self.layerNum, refreshFun)
            self.bgLayer:addChild(self.tabLayer2)
        end
        
        if self.tabLayer1 ~= nil then
            self.tabLayer1:setPosition(ccp(10000,0))
        end
        if self.tabLayer3 ~= nil then
            self.tab3:setCanTouch(false)
            self.tabLayer3:setPosition(ccp(10000,0))
        end
        
        self.tabLayer2:setPosition(ccp(0,0))        
    elseif idx==0 then
            
        if self.tabLayer2~=nil then
            self.tabLayer2:setPosition(ccp(999333,0))
        end
        if self.tabLayer3 ~= nil then
            self.tab3:setCanTouch(false)
            self.tabLayer3:setPosition(ccp(10000,0))
        end
        
        if self.tabLayer1==nil then
            self.tab1=warAirShipStrengTab1:new(self.curShipInfo, self.curPage)
            self.tab1.dialog =self
            self.tabLayer1=self.tab1:init(self, self.layerNum, refreshFun)
            self.bgLayer:addChild(self.tabLayer1)
        end

        self.tabLayer1:setPosition(ccp(0,0))
    elseif idx==2 then
            
        if self.tabLayer2~=nil then
            self.tabLayer2:setPosition(ccp(999333,0))
        end
        if self.tabLayer1 ~= nil then
            self.tabLayer1:setPosition(ccp(10000,0))
        end

        if self.tabLayer3==nil then
            self.tab3=warAirShipStrengTab3:new(self.curShipInfo)
            self.tabLayer3=self.tab3:init(self.layerNum, refreshFun)
            self.bgLayer:addChild(self.tabLayer3)
        end
        self.tab3:setCanTouch(true)
        self.tabLayer3:setPosition(ccp(0,0))
    end
    self:refreshPage(self.curPage)
end

function warAirShipStrengDialog:refreshSome()
    self.curShipInfo=warAirShipStrengApi:getInfoById("a"..self.curPage)
    self:updateQDLb()
    self.nameLb:setString(self.curShipInfo.airShipName)
    self.nameLb:setColor(G_ColorAirShipTb[self.curShipInfo.quality])
end

-- 刷新飞艇强度值
function warAirShipStrengDialog:updateQDLb()
    if self.qdLb and tolua.cast(self.qdLb, "CCLabelTTF") then
        self.curShipInfo=warAirShipStrengApi:getInfoById("a"..self.curPage)
        if self.curShipInfo then
            local qdStr=getlocal("warAirShip_streng_qd", {self.curShipInfo.qdNum})
            self.qdLb:setString(qdStr)
        end

    end
end

function warAirShipStrengDialog:initBtnList(sy)
    local curUseShipId=warAirShipVoApi:getCurUseShipId()
    local pageIdx= self.curPage or tonumber(RemoveFirstChar(curUseShipId))
    self.curShipInfo=warAirShipStrengApi:getInfoById(curUseShipId)

    G_addScale9Sp(self.bgLayer, ccp(0,0), "warAirShip_listBkg.png", CCRect(110,52,1,1), CCSizeMake(G_SW,100), {anchorCcp=ccp(0,0), childNum=10} )

    require "luascript/script/global/ScrollPage"

    sy=sy or 0
    local len=warAirShipVoApi:getShipNum()

    local slideAreaW=G_VisibleSizeWidth - 70
    local slideArea = CCRect(35, sy, slideAreaW, 150)
    local item_scaleTb = {1, 1, 1, 1, 1, 1, 1}
    local iy=44
    local item_posTb = {ccp(slideAreaW*0.5 - 345, iy), ccp(slideAreaW*0.5 - 235, iy), ccp(slideAreaW*0.5 - 120, iy), ccp(slideAreaW*0.5, iy), ccp(slideAreaW*0.5 + 120, iy), ccp(slideAreaW*0.5 + 235, iy), ccp(slideAreaW*0.5 + 345, iy)}
    local item_tintTb = {180, 180, 180, 255, 180, 180, 180}
    local function createItem(idx, ischeck)
        local scrollItem, airshipSp
        if ischeck == true then --被选中
            scrollItem = CCSprite:createWithSpriteFrameName("warAirShip_listBtn1.png")
        else
            scrollItem = CCSprite:createWithSpriteFrameName("warAirShip_listBtn2.png")
        end
        airshipSp = G_showAirShip("a"..idx, nil, true)
        airshipSp:setScale(100/G_getW(airshipSp))
        airshipSp:setPosition(getCenterPoint(scrollItem))
        scrollItem:addChild(airshipSp)
        return scrollItem
    end
    local pageList = {pageIdx-2, pageIdx-1, pageIdx, pageIdx+1, pageIdx+2} --初始页码序列
    if pageIdx==1 then
        pageList = {len-1, len, 1, 2, 3}
    elseif pageIdx==2 then
        pageList = {len, 1, 2, 3, 4}
    elseif pageIdx==len then
        pageList = {len-2, len-1, len, 1, 2}
    elseif pageIdx==len-1 then
        pageList = {len-3, len-2, len-1, len, 1}
    end
    local function createScrollItemCallback(itemIdx, ischeck)
        return createItem(itemIdx, ischeck)
    end
    local function showProps(idx)
        local idx=tonumber(idx)
        if self.pageObj and self.pageObj.refreshItem then
            self.pageObj:refreshItem(idx, true)
        end
        if idx ~= self.curPage then
            self.curPage = idx
            self:refreshPage(idx)
        end
    end
    local function turnPageCallback(idx)
        if self.pageObj and self.pageObj.refreshItem then
            self.pageObj:refreshItem(idx, false)
        end
    end
    require "luascript/script/global/ScrollPage"
    local controller = {pos = item_posTb, scale = item_scaleTb, tint = item_tintTb, mt = 0.3, slideArea = slideArea, createScrollItemCallback = createScrollItemCallback, callback = showProps, turnPageCallback = turnPageCallback}
    self.pageObj = ScrollPage:create(pageList, len, controller, self.layerNum)
    self.pageObj.bgLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.pageObj.bgLayer, 20)

    -- 两个箭头
    G_addSp(self.bgLayer, ccp(30, 45), "newUI_arrow_left.png", {anchorCcp=ccp(0.5,0.5), childNum=22})
    G_addSp(self.bgLayer, ccp(G_SW-30, 45), "newUI_arrow_right.png", {anchorCcp=ccp(0.5,0.5), childNum=22})

    self:initAirShipInfo()
end

function warAirShipStrengDialog:refreshPage(curPage)
    self.curShipInfo=warAirShipStrengApi:getInfoById("a"..curPage)

    local btnY=self.bgSize.height-self.allTabs[1]:getContentSize().height/2-128
    if self.curShipInfo.cfg.airShipType==1 then
        self.allTabs[1]:setPosition(ccp(320-158*0.5, btnY))
        self.allTabs[2]:setPosition(320+158*0.5, btnY)
        self.allTabs[3]:setPosition(99999, btnY)
        
        -- 如果是两个tab，当前在tab3，先刷新按钮到tab1，再刷新界面
        if self.selectedTabIndex==2 then
            self.oldSelectedTabIndex=self.selectedTabIndex
            self:tabClickColor(0)
            self:tabClick(0)
            do return end
        end
    else
        self.allTabs[1]:setPosition(ccp(320-158, btnY))
        self.allTabs[2]:setPosition(320, btnY)
        self.allTabs[3]:setPosition(320+158, btnY)
    end

    local pic=warAirShipVoApi:getCurUseShipId()==self.curShipInfo.sid and "warAirShip_showBtn1.png" or "warAirShip_showBtn2.png"
    self.showSp:initWithSpriteFrameName(pic)

    if self.tab1 and self.tabLayer1 and self.tab1.refreshPage and G_getPx(self.tabLayer1)==0 and self.selectedTabIndex==0 then
        self.tab1:refreshPage(curPage)
    end
    if self.tab2 and self.tabLayer2 and self.tab2.refreshPage and G_getPx(self.tabLayer2)==0 and self.selectedTabIndex==1 then
        self.tab2:refreshPage(curPage)
    end
    if self.tab3 and self.tabLayer3 and self.tab3.refreshPage and G_getPx(self.tabLayer3)==0 and self.selectedTabIndex==2 then
        self.tab3:refreshPage(curPage)
    end

    self.showSp:setAnchorPoint(ccp(0.5,0.5))
    if warAirShipVoApi:getInfoByShipId(self.curShipInfo.sid).noHas then
        self.showSp:setAnchorPoint(ccp(99,0.5))
    end

    local cfg=airshipCfg.airshipList[self.curShipInfo.sid]
    if self.selectedTabIndex==1 or cfg.isNew==nil then
        G_setCache("warAirShipNewSkill"..curPage, "1")
    end
    if G_getCache("warAirShipNewSkill"..curPage)=="1" then
        if self.newSp then
            self.newSp:setVisible(false)
        end
    else
        if self.newSp==nil then
            self.newSp=G_addSp(self.bgLayer, ccp(380, self.bgSize.height-150), "airship_tech_new.png", {anchorCcp=ccp(0.5,0.5), childNum=7})
        else
            self.newSp:setVisible(true)
        end
    end
end

function warAirShipStrengDialog:initAirShipInfo()

    local function setShowFun()
        if warAirShipVoApi:getCurUseShipId()==self.curShipInfo.sid then
            do return end
        end
        local function initDataFun(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                warAirShipVoApi:initData(sData.data.userairship)
                local pic=warAirShipVoApi:getCurUseShipId()==self.curShipInfo.sid and "warAirShip_showBtn1.png" or "warAirShip_showBtn2.png"
                self.showSp:initWithSpriteFrameName(pic)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_set_success"),30)
            end
        end
        socketHelper:airship_show(self.curShipInfo.sid, initDataFun)
    end
    local pic=warAirShipVoApi:getCurUseShipId()==self.curShipInfo.sid and "warAirShip_showBtn1.png" or "warAirShip_showBtn2.png"
    self.showSp=G_addSp(self.bgLayer, ccp(40,G_SH-120), pic, {anchorCcp=ccp(0.5, 0.5), childNum=2, layerNum=self.layerNum, touchNum=3, callFun=setShowFun})

    local nameBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-86), "warAirShip_nameBkg.png", {anchorCcp=ccp(0.5,1)})
    self.nameLb=G_addLb(nameBkg, ccp(G_getW(nameBkg)*0.5, G_getH(nameBkg)*0.5), self.curShipInfo.airShipName, G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    local qdStr=getlocal("warAirShip_streng_qd", {self.curShipInfo.qdNum})
    self.qdLb=G_addLb(self.bgLayer, ccp(G_SW-5, G_SH-86-G_getH(nameBkg)*0.5), qdStr, G_getLS(22,18), {anchorCcp=ccp(1,0.5)})
end


function warAirShipStrengDialog:tick()
    if self and self.bgLayer and self.tab1 and self.tabLayer1 and self.selectedTabIndex==0 then 
        self.tab1:tick()
    end
    if self and self.bgLayer and self.tab2 and self.tabLayer2 and self.selectedTabIndex==1 then 
        self.tab2:tick()
    end
    if self and self.bgLayer and self.tab3 and self.tabLayer3 and self.selectedTabIndex==2 then 
        self.tab3:tick()
    end
end

function warAirShipStrengDialog:dispose()
    if self.callFun then
        self.callFun()
    end

    local len=warAirShipVoApi:getShipNum()
    G_rp("public/warAirShip/warAirShip", 1)
    G_rp("public/warAirShip/warAirShip_streng", 1)
    G_rp("public/warAirShip/warAirShip_techTree", 1)
    G_rp("public/warAirShip/warAirShip_techIcon", 1)

    if self.tab1~=nil then
        self.tab1:dispose()
    end
    if self.tab2~=nil then
        self.tab2:dispose()
    end
    if self.tab3~=nil then
        self.tab3:dispose()
    end
    self.tab1 = nil
    self.tabLayer1 = nil
    self.tab2 = nil
    self.tabLayer2 = nil
    self.tab3 = nil
    self.tabLayer3 = nil
    self.layerNum = nil

    eventDispatcher:removeEventListener("airship.refresh.qd", self.refreshListener)

    self=nil
end