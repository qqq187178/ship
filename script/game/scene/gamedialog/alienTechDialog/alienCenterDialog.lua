-- 异星中心（异星科技与异星工厂合并产物）
alienCenterDialog=commonDialog:new()

function alienCenterDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.leftBtn=nil
    nc.expandIdx={}
    nc.layerNum=layerNum
    nc.tipSp=nil
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienTech/alien_tech_image_1.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienTech/alien_tech_image_2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienTech/alien_tech_image_3.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc
end

--设置或修改每个Tab页签
function alienCenterDialog:resetTab()

    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+23+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)

         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end

    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
        

end

function alienCenterDialog:initFunctionTb()

    local tipFontSize = 25

    self.functionTb = {}

    -- 异星科技
    local function callFunc1()
        require "luascript/script/game/scene/gamedialog/alienTechDialog/alienTechDialog"
        local td = alienTechDialog:new(1,nil,self)
        local tbArr={} --{getlocal("alien_tech_sub_title1"),getlocal("alien_tech_sub_title2"),getlocal("alien_tech_sub_title3")}
        local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alien_tech_title"),true,self.layerNum+1)
        sceneGame:addChild(vd,self.layerNum+1)
    end
    local function infoFunc1()
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("alien_tech_tip_info_2"),getlocal("alien_tech_tip_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local alienTechTb={icon="alien_tech_icon.png",nameKey="alien_tech_title",callBack=callFunc1,callBack2=infoFunc1,index=1}
    table.insert(self.functionTb,alienTechTb)

    -- 异星资源
    local function callFunc2()
        require "luascript/script/game/scene/gamedialog/alienTechDialog/alienTechDialog"
        local td = alienTechDialog:new(3,nil,self)
        local tbArr={} --{getlocal("alien_tech_sub_title1"),getlocal("alien_tech_sub_title2"),getlocal("alien_tech_sub_title3")}
        local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alien_tech_sub_title3"),true,self.layerNum+1)
        sceneGame:addChild(vd,self.layerNum+1)
    end
    local function infoFunc2()
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("alien_res_tip_info_2"),getlocal("alien_res_tip_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local alienResourceTb={icon="alien_tech_res_1.png",nameKey="alien_tech_sub_title3",callBack=callFunc2,callBack2=infoFunc2,index=2}
    table.insert(self.functionTb,alienResourceTb)

    -- 异星改造车间
    local function callFunc3()
        alienTechVoApi:showAlienTechFactoryDialog(self.layerNum+1)
    end
    local function infoFunc3()
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("alien_factory_tip_info_4"),getlocal("alien_factory_tip_info_3"),getlocal("alien_factory_tip_info_2"),getlocal("alien_factory_tip_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local upgradeShipTb={icon="alien_remake_icon.png",nameKey="alien_tech_upgrade_ship_name",callBack=callFunc3,callBack2=infoFunc3,index=3}
    table.insert(self.functionTb,upgradeShipTb)

    if base.alienShopSwitch==1 then
        -- 神秘商店
        local function callFunc4()
            if playerVoApi:getPlayerLevel()>=alienShopCfg.shopOpenLevel then
                alienTechVoApi:showAlienShopDialog(self.layerNum+1)
            else
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alien_shop_unlock_player_level",{alienShopCfg.shopOpenLevel}),nil,3)
            end
        end
        local function infoFunc4()
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("alien_shop_tip_info_3"),getlocal("alien_shop_tip_info_2"),getlocal("alien_shop_tip_info_1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local mysteryShopTb={icon="alien_shop_icon.png",nameKey="alien_tech_mystery_shop_name",callBack=callFunc4,callBack2=infoFunc4,index=4}
        table.insert(self.functionTb,mysteryShopTb)
    end

    if base.alienArmsSwitch==1 and playerVoApi:getPlayerLevel()>=alienArmsCfg.main.showlevel then
        -- 异星战略
        local function callFunc5()
            alienArmsVoApi:showEnterDialog(self.layerNum+1)
        end
        local function infoFunc5()
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("alienArms_info3"),getlocal("alienArms_info2"),getlocal("alienArms_info1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local alienArmsTb={icon="alienArms_icon.png",iconbg="blueBg.png",nameKey="alienArms_name",callBack=callFunc5,callBack2=infoFunc5,index=-1}
        table.insert(self.functionTb,alienArmsTb)
    end

    if base.alienTowerSwitch==1 and playerVoApi:getPlayerLevel()>=alienArmsCfg.main.showlevel then
        -- 异能塔
        local function callFunc5()
            alienArmsVoApi:showTowerHelloDialog(self.layerNum+1)
        end
        local function infoFunc5()
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("alienTower_info3"),getlocal("alienTower_info2"),getlocal("alienTower_info1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local alienTowerTb={icon="alienArms_difficult_3.png",iconbg="blueBg.png",nameKey="alienTower_name",callBack=callFunc5,callBack2=infoFunc5,index=0}
        table.insert(self.functionTb,alienTowerTb)
    end


    -- 按钮排序
    local function sortAsc(a, b)
        if a and b and a.index and b.index and tonumber(a.index) and tonumber(b.index) then
            return a.index < b.index
        end
    end
    table.sort(self.functionTb,sortAsc)
end

--设置对话框里的tableView
function alienCenterDialog:initTableView()
    self:initFunctionTb()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-25-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function alienCenterDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.functionTb)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(400,160) 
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
        backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, hei))
        backSprie:ignoreAnchorPointForPosition(false);
        backSprie:setAnchorPoint(ccp(0,0));
        backSprie:setTag(1000+idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)

        if self.functionTb[idx+1].icon == "alien_tech_res_1.png" then
            local iconbg = CCSprite:createWithSpriteFrameName("Icon_BG.png")
            iconbg:setAnchorPoint(ccp(0,0.5))
            iconbg:setScale(1.3)
            iconbg:setPosition(ccp(10,backSprie:getContentSize().height/2))
            backSprie:addChild(iconbg,1)
        end

        local mIcon=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
        mIcon:setAnchorPoint(ccp(0,0.5))
        mIcon:setPosition(ccp(10,backSprie:getContentSize().height/2))
        backSprie:addChild(mIcon,2)

        if self.functionTb[idx+1].iconbg then
            local iconBgSp=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].iconbg)
            iconBgSp:setAnchorPoint(ccp(0.5,0.5))
            iconBgSp:setPosition(mIcon:getPositionX()+mIcon:getContentSize().width/2,mIcon:getPositionY())
            backSprie:addChild(iconBgSp,1) 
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
        local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onSelectAll,nil,getlocal("allianceWar_enter"),G_t8)
        selectAllItem:setAnchorPoint(ccp(1,0.5))
        selectAllItem:setEnabled(true)
        local selectAllBtn=CCMenu:createWithItem(selectAllItem)
        selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height/2))
        backSprie:addChild(selectAllBtn)
       
        if self.functionTb[idx+1].type==3 then
            self.tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
            self.tipSp:setPosition(ccp(selectAllItem:getContentSize().width-10,selectAllItem:getContentSize().height-10))
            self.tipSp:setTag(11)
            self.tipSp:setVisible(false)
            selectAllItem:addChild(self.tipSp)
            if serverWarTeamVoApi:isTotalShowTip()==true then
                self.tipSp:setVisible(true)
            end
        end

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
function alienCenterDialog:tabClick(idx)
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
function alienCenterDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function alienCenterDialog:cellClick(idx)

end

function alienCenterDialog:tick()
    if self.tipSp then
        if serverWarTeamVoApi:isTotalShowTip()==true then
            self.tipSp:setVisible(true)
        else
            self.tipSp:setVisible(false)
        end
    end
end

function alienCenterDialog:gotoCellByIndex(index)
    if self.functionTb then
        for k,v in pairs(self.functionTb) do
            if v.index==index then
                v.callBack()
                do return end
            end
        end
    end
end

function alienCenterDialog:gotoCellByIdx(idx)
  if self.functionTb and self.functionTb[idx+1] and self.functionTb[idx+1].callBack then
    self.functionTb[idx+1].callBack()
  end
end

function alienCenterDialog:dispose()
    self.tipSp=nil
    self.expandIdx=nil
    self.leftBtn=nil
    self.layerNum=nil
    self=nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienTech/alien_tech_image_1.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienTech/alien_tech_image_1.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienTech/alien_tech_image_2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienTech/alien_tech_image_2.png")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienTech/alien_tech_image_3.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienTech/alien_tech_image_3.png")
end




