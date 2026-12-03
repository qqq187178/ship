accessoryDialogTab1={}

function accessoryDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.parent=nil
    self.tankLayer=nil
    self.curTankTab=nil

    require "luascript/script/config/gameconfig/abilityCfg"
    return nc
end

function accessoryDialogTab1:init(layerNum,parent)

    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.allTabs = {}
    local tbArr = {getlocal("tanke"),getlocal("jianjiche"),getlocal("zixinghuopao"),getlocal("huojianche")}
    local itemArr = CCArray:create()
    for k,v in pairs(tbArr) do
        local function tabSubClick(tag)
            self:toPageHandler(tag)
            return self:tabClick(tag)
        end
        local tabBtnItem = CCMenuItemImage:create("tabBtnSmall.png","tabBtnSmall_Selected.png","tabBtnSmall_Selected.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        tabBtnItem:registerScriptTapHandler(tabSubClick)
        tabBtnItem:setTag(k)
        tabBtnItem:setScale(0.775)
        tabBtnItem:setPosition(ccp(10+tabBtnItem:getContentSize().width*0.775*(0.5+(k-1)*1.01),G_VisibleSizeHeight-120))
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,25,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setColor(ccc3(283,247,255))
        lb:setTag(101)
        tabBtnItem:addChild(lb)

        itemArr:addObject(tabBtnItem)

        -- 页签红点
        self["redPoint"..k] = G_addSp(tabBtnItem, ccp(G_getW(tabBtnItem),G_getH(tabBtnItem)), "NumBg.png", {anchorCcp=ccp(1, 1), childNum=1})
        self["redPoint"..k]:setVisible(false)
    end
    local tabBtn = CCMenu:createWithArray(itemArr)
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    tabBtn:setPosition(0,0)
    self.bgLayer:addChild(tabBtn,3)

    self:initTank()
    self:initDesc()

    local fontSize = 23
    if G_getCurChoseLanguage()=="ru" then
        fontSize = 20
    end
    local btnScale = 1
    local function bagHandler(tag,object)
        accessoryVoApi:showBagDialog(self.layerNum+1)
    end
    local bagItem=GetButtonItem6("newUI_btn5.png",bagHandler,getlocal("accessory_title_3"),fontSize)
    bagItem:setScale(btnScale)
    bagItem:setPosition(ccp(20+bagItem:getContentSize().width*btnScale/2,60))

    -- 页签红点
    self.redPointBag = G_addSp(bagItem, ccp(G_getW(bagItem),G_getH(bagItem)), "NumBg.png", {anchorCcp=ccp(1, 1), childNum=1})
    self.redPointBag:setVisible(false)
    
    local function shopHandler(tag,object)
        accessoryVoApi:showExchangeDialog(self.layerNum+1)
    end
    local shopItem=GetButtonItem6("newUI_btn5.png",shopHandler,getlocal("code_gift"),fontSize)
    shopItem:setScale(btnScale)
    shopItem:setPosition(ccp(20+bagItem:getContentSize().width*btnScale+shopItem:getContentSize().width*btnScale/2+20,60))

    local function backHandler(tag,object)
        self:close()
    end
    local backItem=GetButtonItem6("newUI_btn4.png",backHandler,getlocal("coverFleetBack"),fontSize)
    backItem:setScale(btnScale)
    backItem:setPosition(ccp(self.bgLayer:getContentSize().width-20-backItem:getContentSize().width*btnScale/2,60))

    local menu=CCMenu:createWithItem(bagItem)
    menu:addChild(shopItem)
    menu:addChild(backItem)
    menu:setPosition(ccp(0,0))
    menu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(menu,1)

    bagItem:setTag(11)
    shopItem:setTag(12)
    backItem:setTag(13)

    local function dialogListener(event,data)
        local infoBtn=tolua.cast(self.bgLayer:getChildByTag(100),"CCMenu")
        if(data.type==1)then
            self.tankLayer:setEnabled(false)
            infoBtn:setVisible(false)
            infoBtn:setEnabled(false)
        else
            self.tankLayer:setEnabled(true)
            infoBtn:setVisible(true)
            infoBtn:setEnabled(true)
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("accessory.dialog.tankDetail",self.dialogListener)

    local function refreshListener(event,data)
        for k,v in pairs(data.type) do
            if(v==4)then
                self:refresh()
                break
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("accessory.data.refresh",refreshListener)

    if G_getCache("hcgc_task_guid11")=="true" then
        if hcgcGuidCfg and hcgcGuide then
            local firstPos=self.dlist[1]:getFirstNullPos()
            hcgcGuidCfg[11][2].flickerPos=firstPos
            hcgcGuide:toNextStep(11, 2, "hcgc_task_guid11")
        else
            if hcgcGuide then
                hcgcGuide:stopGuide()
            end
            G_setCache("hcgc_task_guid11", "false")
        end
    end
    return self.bgLayer
end

function accessoryDialogTab1:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(101),"CCLabelTTF")
            tabBtnLabel:setColor(G_ColorWhite)
        else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(101),"CCLabelTTF")
            tabBtnLabel:setColor(G_TabLBColorGreen)
        end
    end

    for k,v in pairs(self.list) do
        if idx==k then
            self.tankLayer.page = k
            v:setVisible(true)
            v:setPosition(ccp(0,0))
        else
            v:setVisible(false)
            v:setPosition(ccp(99999,0))
        end
    end

    for k,v in pairs(self.dlist) do
        if idx==k then
            v.isShow = true
        else
            if v.open==true then
                v:switchShowDetail()
            end
            v.isShow = false
        end
    end
    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state and state ~= "false" and taskCfg.type == "jq17" then
        local state,taskCfg,step = chapterTaskVoApi:getGuideState()
        if state and state ~= false then
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.accessory then
                        if self and self.bgLayer then
                            accessoryVoApi:onRefreshData(sData.data.accessory)
                            self:chapterTaskGuide()
                        end
                    end
                end
            end
            socketHelper:getAllAccesory(onRequestEnd)
        end
    end
end

function accessoryDialogTab1:toPageHandler(topage)
    if self.curTankTab and self.dlist and self.dlist[topage] then
        self.curTankTab.isShow=false
        self.curTankTab = self.dlist[topage]
        self.curTankTab.isShow=true
        if(self.curTankTab.needRefresh and self.curTankTab.refresh)then
            self.curTankTab:refresh()
        end
    end
end

function accessoryDialogTab1:initTank()
    self.list={}
    self.dlist={}
    require "luascript/script/game/scene/gamedialog/accessory/new/accessoryDialogTankNew"
    for i=1,4 do
        local atDialog=accessoryDialogTank:new(self)
        local layer=atDialog:init(self.layerNum,i)
        self.bgLayer:addChild(layer,1)
        if i==1 then
            layer:setPosition(ccp(0,0))
        else
            layer:setPosition(ccp(99999,0))
            layer:setVisible(false)
        end

        self.list[i]=layer
        self.dlist[i]=atDialog
    end
    require "luascript/script/componet/pageDialog"
    self.tankLayer=pageDialog:new()
    local page=1
    local isShowBg=false
    local isShowPageBtn=true
    local function onPage(topage)
        self:toPageHandler(topage)
        -- 点击页签，显示layer
        self:tabClick(topage)
    end
    local tankHeight=256
    if(G_isIphone5()==false and G_isIphoneX() == false)then
        tankHeight=tankHeight*0.9
    end
    local posY=G_VisibleSizeHeight - 465
    if G_isIphone5()==false and G_isIphoneX() == false then
        posY = G_VisibleSizeHeight - 415
    end
    local leftBtnPos=ccp(15,posY)
    local rightBtnPos=ccp(self.bgLayer:getContentSize().width-15,posY)
    self.tankLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,0),self.layerNum,page,self.list,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,nil,nil,nil,"acc_left_btn.png")
    self.curTankTab=self.dlist[1]
    self.curTankTab.isShow=true

    self:tabClick(1,false)
end

function accessoryDialogTab1:initPageFlag()
    self.pageFlagPosXTb={G_VisibleSizeWidth/2-90,G_VisibleSizeWidth/2-30,G_VisibleSizeWidth/2+30,G_VisibleSizeWidth/2+90}
    local tankHeight=256
    if(G_isIphone5()==false and G_isIphoneX() == false)then
        tankHeight=tankHeight*0.9
    end
    local posY=G_VisibleSizeHeight - 250 - tankHeight - 80 - 20
    for i=1,4 do
        local pageFlag=CCSprite:createWithSpriteFrameName("circlenormal.png")
        pageFlag:setPosition(ccp(self.pageFlagPosXTb[i],(G_VisibleSizeHeight-160)/3+80))
        self.bgLayer:addChild(pageFlag,1)
    end

    self.curPageFlag=CCSprite:createWithSpriteFrameName("circleSelect.png")
    self.curPageFlag:setPosition(ccp(self.pageFlagPosXTb[1],posY))
    self.bgLayer:addChild(self.curPageFlag,2)
end

function accessoryDialogTab1:hidePageLayer()
    if self and self.tankLayer then
        if self.tankLayer.hide then
            self.tankLayer:hide()
        end
    end
end
function accessoryDialogTab1:showPageLayer()
    if self and self.tankLayer then
        if self.tankLayer.show then
            self.tankLayer:show()
        end
    end
end

function accessoryDialogTab1:initDesc()
    local function showInfo()
        PlayEffect(audioCfg.mouseClick)
        local tabStr={};
        local tabColor ={};
        local td=smallDialog:new()
        tabStr = {"\n",getlocal("accessory_desc"),"\n"}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,{nil,G_ColorYellow,nil})
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local infoItem = GetButtonItem("ladder_info_btn.png","ladder_info_btn_down.png","ladder_info_btn_down.png",showInfo,11,nil,nil)
    infoItem:setScale(0.8)
    infoItem:setAnchorPoint(ccp(1,1))
    local infoBtn = CCMenu:createWithItem(infoItem);
    infoBtn:setTag(100)
    infoBtn:setAnchorPoint(ccp(1,0.5))
    if G_isIphone5()==true or G_isIphoneX() == true then
        infoBtn:setPosition(ccp(G_VisibleSizeWidth-10,G_VisibleSizeHeight - 175))
    else
        infoBtn:setPosition(ccp(G_VisibleSizeWidth-10,G_VisibleSizeHeight - 165))
    end
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-3);
    self.bgLayer:addChild(infoBtn,3);
end

function accessoryDialogTab1:refresh()

    if self.dlist then
        for k,v in pairs(self.dlist) do
            if(v~=nil)then
                if(v.isShow)then
                    v:refresh()
                else
                    v.needRefresh=true
                end
            end
        end
    end
    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state and state ~= "false" and taskCfg.type == "jq17" and step < 16 then
        self:chapterTaskGuide()
    end
    
end

function accessoryDialogTab1:close()
    self.parent:close()
end

function accessoryDialogTab1:chapterTaskGuide()
    local state,taskCfg,step = chapterTaskVoApi:getGuideState()

    local accCount = 0
    local curEquipCount = 0
    for k, v in pairs(accessoryVoApi.equip) do
        for k2, v2 in pairs(v) do
            curEquipCount = curEquipCount + 1
            if v2 and v2.lv >= taskCfg.num[2] then
                accCount = accCount+1
            end
        end
    end
    if accCount >= taskCfg.num[1] then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("taskGuide_lb_taskCompleted"),30,ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
		chapterTaskVoApi:stopCurStep()
		return
    end

    -- USE_PRINT_R = 1
    print_r(accessoryVoApi.unUsedAccessory,"unused"..curEquipCount)

    for j = 1, 4, 1 do --页签1～4
        for i = 1, 8, 1 do --8个配件位置
            if(accessoryVoApi.equip ~= nil and accessoryVoApi.equip["t"..j] ~= nil and accessoryVoApi.equip["t"..j]["p"..i] ~= nil and accessoryVoApi.equip["t"..j]["p"..i].lv < taskCfg.num[2])then--taskCfg.num[2]
                if j ~= self.tankLayer.page then
                    chapterTaskVoApi:setGuideState(true,taskCfg,j+1)
                    chapterTaskVoApi:startCurStep()
                    return
                else
                    chapterTaskVoApi:setGuideState(true,taskCfg,i+15)
                    chapterTaskVoApi:startCurStep()
                    return
                end
            end
        end
    end 

    for j = 1, 4, 1 do --页签1～4
        for i = 1, 8, 1 do --8个配件位置
            if(accessoryVoApi.unUsedAccessory ~= nil and accessoryVoApi.unUsedAccessory["t"..j] ~= nil and accessoryVoApi.unUsedAccessory["t"..j]["p"..i] ~= nil and accessoryVoApi.unUsedAccessory["t"..j]["p"..i].lv)then--taskCfg.num[2]
                if j ~= self.tankLayer.page then
                    chapterTaskVoApi:setGuideState(true,taskCfg,j+1)
                    chapterTaskVoApi:startCurStep()
                    return
                else
                    chapterTaskVoApi:setGuideState(true,taskCfg,i+5)
                    chapterTaskVoApi:startCurStep()
                    return
                end
            end
        end
    end 

    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("taskGuide_lb_noAcc"),30,ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    chapterTaskVoApi:stopCurStep()
end

function accessoryDialogTab1:tick()
    -- 红点刷新
    for i = 1, 4 do
        local hasNew = false
        for k = 1, 8 do
            hasNew = accessoryVoApi:getLocalBuildBubbleFlag(1, i, k)
            if hasNew == true then
                do break end
            end
        end
        
        if self["redPoint"..i] and tolua.cast(self["redPoint"..i], "LuaCCSprite") then
            self["redPoint"..i]:setVisible(hasNew)
        end
    end

    -- 仓库红点刷新
    local isEnough = accessoryVoApi:getLocalBuildBubbleFlag(2)
    self.redPointBag:setVisible(isEnough)

end

function accessoryDialogTab1:dispose()

    eventDispatcher:removeEventListener("accessory.data.refresh",self.refreshListener)
    eventDispatcher:removeEventListener("accessory.dialog.tankDetail",self.dialogListener)

    if self.dlist then
        for k,v in pairs(self.dlist) do
            if v and v.dispose then
                v:dispose()
            end
        end
    end
    if self and self.tankLayer and self.tankLayer.dispose then
        self.tankLayer:dispose()
    end

    for i = 1, 4 do
        self["redPoint"..i] = nil
    end
    self.redPointBag = nil

    self.list=nil
    self.dlist=nil
    self.tankLayer=nil
    self.curTankTab=nil
    self.bgLayer=nil
    self.layerNum=nil

    spriteController:removeTexture("boatImage/pressedPkg/accessoryNew/accessoryMainBg.jpg")
    spriteController:removeTexture("public/reactor/reactor_bestTitleBg.jpg")
end


