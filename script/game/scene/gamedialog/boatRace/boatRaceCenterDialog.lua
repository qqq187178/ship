
-- 战舰中心 （大洋牛仔 战舰涂装）
boatRaceCenterDialog=commonDialog:new()

function boatRaceCenterDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    return nc
end

--设置或修改每个Tab页签
function boatRaceCenterDialog:resetTab()
    
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))

end

function boatRaceCenterDialog:initFunctionTb()

    local tipFontSize = G_getLS(25,20)

    self.functionTb = {}

    if base.boatRaceSwitch==1 then
        -- 大洋牛仔
        local function callFunc1()
            boatRaceVoApi:showMainDialog(self.layerNum+1)
        end
        local function infoFunc1()
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("boatRace_raceText2"),getlocal("boatRace_raceText1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize,nil,nil,nil,true)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local boatRaceTb={icon="boatRace_mainIcon.png",iconbg="blueBg.png",nameKey="boatRace_title",callBack=callFunc1,callBack2=infoFunc1,index=1}
        table.insert(self.functionTb,boatRaceTb)

        -- 大洋商店
        local function callFunc2()
            boatRaceVoApi:showShopDialog(self.layerNum+1)
        end
        local function infoFunc2()
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("boatRace_shopText3"),getlocal("boatRace_shopText2",{boatRaceCfg.main.refreshShop[1]..":"..boatRaceCfg.main.refreshShop[2],math.floor(boatRaceCfg.main.storeRenew/86400)}),getlocal("boatRace_shopText1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize,nil,nil,nil,true)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local boatRaceShopTb={icon="boatRaceShopIcon.png",iconbg="blueBg.png",nameKey="boatRace_shopTitle",callBack=callFunc2,callBack2=infoFunc2,index=2}
        table.insert(self.functionTb,boatRaceShopTb)
    end

    if base.boatSkinSwitch==1 then
        -- 战舰涂装
        local function callFunc3()
            boatSkinVoApi:showMainDialog(self.layerNum+1)
        end
        local function infoFunc3()
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("boatSkin_indexText7"),getlocal("boatSkin_indexText6"),getlocal("boatSkin_indexText5"),getlocal("boatSkin_indexText4"),getlocal("boatSkin_indexText3"),getlocal("boatSkin_indexText2"),getlocal("boatSkin_indexText1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize,nil,nil,nil,true)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local boatSkinTb={icon="boatSkin_buildIcon.png",iconbg="blueBg.png",nameKey="boatSkin_title",callBack=callFunc3,callBack2=infoFunc3,index=3}
        table.insert(self.functionTb,boatSkinTb)

        -- 按钮排序
        local function sortAsc(a, b)
            if a and b and a.index and b.index and tonumber(a.index) and tonumber(b.index) then
                return a.index < b.index
            end
        end
        table.sort(self.functionTb,sortAsc)
    end
end

--设置对话框里的tableView
function boatRaceCenterDialog:initTableView()
    self:initFunctionTb()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,self.bgLayer:getContentSize().height-25-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function boatRaceCenterDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.functionTb)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,160) 
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function cellClick(hd,fn,idx)
        end
        local hei =150
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",capInSet,cellClick)
        backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30, hei))
        backSprie:ignoreAnchorPointForPosition(false);
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setPosition(ccp(5,5))
        backSprie:setTag(1000+idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)

        local mIcon=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
        mIcon:setAnchorPoint(ccp(0,0.5))
        mIcon:setPosition(ccp(20,backSprie:getContentSize().height/2))
        backSprie:addChild(mIcon,2)

        if self.functionTb[idx+1].iconbg then
            local iconBg = CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].iconbg)
            iconBg:setAnchorPoint(ccp(0.5,0.5))
            iconBg:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width/2,mIcon:getPositionY()))
            backSprie:addChild(iconBg,1)
        end

        local nameFontSize = 28
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            nameFontSize = 25
        end
        local qualityLb=GetTTFLabelWrap(getlocal(self.functionTb[idx+1].nameKey),G_t4,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        qualityLb:setAnchorPoint(ccp(0,1))
        qualityLb:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width+15,backSprie:getContentSize().height-30-30))
        backSprie:addChild(qualityLb)

        local function callBack()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.functionTb[idx+1].callBack2()
            end
        end

        local menuItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",callBack,11,nil,nil)
        local menu = CCMenu:createWithItem(menuItem)
        menu:setPosition(ccp(360,backSprie:getContentSize().height/2))
        menu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(menu,3)

        local function onSelectAll()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.functionTb[idx+1].callBack()
            end
        end
        local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onSelectAll,nil,getlocal("allianceWar_enter"),25)
        selectAllItem:setAnchorPoint(ccp(1,0.5))
        selectAllItem:setEnabled(true)
        local selectAllBtn=CCMenu:createWithItem(selectAllItem)
        selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height/2))
        backSprie:addChild(selectAllBtn)
       
        -- if self.functionTb[idx+1].type==3 then
        --     self.tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
        --     self.tipSp:setPosition(ccp(selectAllItem:getContentSize().width-10,selectAllItem:getContentSize().height-10))
        --     self.tipSp:setTag(11)
        --     self.tipSp:setVisible(false)
        --     selectAllItem:addChild(self.tipSp)
        -- end

        return cell
   elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

--点击tab页签 idx:索引
function boatRaceCenterDialog:tabClick(idx)
        PlayEffect(audioCfg.mouseClick)
        
        for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            self:doUserHandler()
            self:getDataByType(idx)
            
         else
            v:setEnabled(true)
         end
    end

    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function boatRaceCenterDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function boatRaceCenterDialog:cellClick(idx)

end

function boatRaceCenterDialog:tick()

end

function boatRaceCenterDialog:isShowLayer()
    if self and self.bgLayer then
        return self.bgLayer:isVisible()
    end
    return false
end

function boatRaceCenterDialog:dispose()
    self=nil
end




