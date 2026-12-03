-- 获取途径通用小面板
-- item 道具数据  FormatItem
-- curNum 当前拥有数量
-- needNum 需要花费数量
-- challangeList 途径数据 格式={title="",desc="",goto=function}
-- successCallBack 点击前往回调
tenderGetExpSmallDialog=smallDialog:new()
function tenderGetExpSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 750
    nc.dialogBg = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")
    -- 引力失常的plist
    G_ap("boatImage/mainUi/activity/speedupDiscImage")
    return nc
end

function tenderGetExpSmallDialog:init(item,curNum,needNum,challangeList,layerNum,successCallBack)

    self.layerNum=layerNum

    local function touchHandler()
        
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)

    local size=CCSizeMake(600,660)
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:userHandler()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    local closeBtnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",close,nil,getlocal("fight_close"),25)
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width/2,50))
    self.bgLayer:addChild(closeBtn,2)

    local LbY = 530
    -- 道具信息
    local icon = G_getItemIcon(item,100,true,layerNum)
    icon:ignoreAnchorPointForPosition(false)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setPosition(ccp(100,self.bgSize.height-40))
    icon:setIsSallow(false)
    icon:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(icon,1)

    local propNameLb=GetTTFLabelWrap(item.name,G_t5,CCSize(300, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    propNameLb:setPosition(icon:getPositionX()+icon:getContentSize().width+10,self.bgSize.height-50)
    propNameLb:setAnchorPoint(ccp(0,1));
    self.bgLayer:addChild(propNameLb)

    local propNumLb = GetTTFLabelWrap(getlocal("tender_exp",{FormatNumber(curNum),FormatNumber(needNum)}),G_t5,CCSize(300, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    propNumLb:setAnchorPoint(ccp(0,1))
    propNumLb:setPosition(ccp(icon:getPositionX()+icon:getContentSize().width+10,propNameLb:getPositionY()-propNameLb:getContentSize().height-10))
    self.bgLayer:addChild(propNumLb)

    if curNum>=needNum then
        propNumLb:setColor(G_ColorEquipGreen)
    else
        propNumLb:setColor(G_ColorRedFlower)
    end

    local function touch( ... )
       
    end
    local temH = icon:getPositionY()-icon:getContentSize().height-100
    local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("allianceWar2_reward_bg.png",CCRect(40, 40, 10, 10),touch)
    bgSp:setAnchorPoint(ccp(0.5,0))
    bgSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20,temH))
    bgSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,90))
    self.bgLayer:addChild(bgSp)

    local lbSize=G_t5
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        lbSize=20
    end
    local getPropDescLb=GetTTFLabelWrap(getlocal("get_prop_channel_Desc"),lbSize,CCSize(bgSp:getContentSize().width-20, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    getPropDescLb:setPosition(bgSp:getContentSize().width/2,bgSp:getContentSize().height-10)
    getPropDescLb:setAnchorPoint(ccp(0.5,1));
    bgSp:addChild(getPropDescLb)
    -- getPropDescLb:setColor(G_ColorYellowPro)
    
    
    local isMoved=false
    local cellWidth=self.bgLayer:getContentSize().width-40
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            -- return SizeOfTable(heroEquipVoApi:getPropChannelList(item.id))
            return #challangeList
        elseif fn=="tableCellSizeForIndex" then
            local cellHeight=140
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local temHeight = 120
            local temLbHeight = 28
            local cellData = challangeList[idx+1]
            local titleStr = cellData.title
            local subDescStr = cellData.desc
            local isUnlock = cellData.goto~=nil
            local function clickEquipHandler( ... )
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
                if self.refreshData.tableView and self.refreshData.tableView:getScrollEnable()==true and self.refreshData.tableView:getIsScrolled()==true then
                    return
                end
                if isUnlock==false then
                    return
                end
                self:close()
                if successCallBack then
                    successCallBack()
                end
                if cellData and cellData.goto then
                    cellData.goto()
                end
            end
            local sprieBg=LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(45, 28, 1, 1),clickEquipHandler)
            sprieBg:setContentSize(CCSizeMake(cellWidth,temHeight-10))
            sprieBg:setAnchorPoint(ccp(0.5,1))
            sprieBg:setPosition(ccp(cellWidth/2,temHeight))
            sprieBg:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(sprieBg)

            local subTitleSp=CCSprite:createWithSpriteFrameName("newUI_task_time_bg.png")
            local function nilFunc()
            end
            local subTitleSp=LuaCCScale9Sprite:createWithSpriteFrameName("allianceWar2_sub_title_bg.png",CCRect(30, 22, 1, 1),nilFunc)
            subTitleSp:setContentSize(CCSizeMake(cellWidth-100,44))
            subTitleSp:setAnchorPoint(ccp(0,0.5))
            subTitleSp:setPosition(ccp(-2,sprieBg:getContentSize().height+3))
            cell:addChild(subTitleSp,2)
            
            
            local subTitleLb=GetTTFLabelWrap(titleStr,G_t5,CCSize(subTitleSp:getContentSize().width-20, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            subTitleLb:setPosition(ccp(10,subTitleSp:getContentSize().height/2+2))
            subTitleLb:setAnchorPoint(ccp(0,0.5));
            subTitleSp:addChild(subTitleLb)

            
            local subDescLb=GetTTFLabelWrap(subDescStr,G_t5,CCSize(sprieBg:getContentSize().width-120, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            subDescLb:setPosition(ccp(10,sprieBg:getContentSize().height-subTitleSp:getContentSize().height/2-10))
            subDescLb:setAnchorPoint(ccp(0,1));
            sprieBg:addChild(subDescLb)
            
            
            local addH = 0
            if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
                addH = -20
            end
            if isUnlock==true then
                local equipBtn=GetButtonItem("newUI_IconReturnBtn.png","newUI_IconReturnBtn_Down.png","newUI_IconReturnBtn_Down.png",clickEquipHandler,11,nil,0)
                local equipMenu=CCMenu:createWithItem(equipBtn)
                equipMenu:setAnchorPoint(ccp(0.5,0.5))
                equipMenu:setPosition(ccp(sprieBg:getContentSize().width-50,sprieBg:getContentSize().height/2))
                equipMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                sprieBg:addChild(equipMenu,1)
            else
                local unlockStr="local_war_stage_1"
                local lockLb=GetTTFLabel(getlocal(unlockStr),G_t5)
                lockLb:setPosition(ccp(sprieBg:getContentSize().width-25,sprieBg:getContentSize().height/2+addH))
                lockLb:setAnchorPoint(ccp(1,0.5));
                sprieBg:addChild(lockLb)
                lockLb:setColor(G_ColorRed)
            end
            

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,temH-55),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-5)
    self.refreshData.tableView:setAnchorPoint(ccp(0.5,0))
    self.refreshData.tableView:setPosition(ccp(20,bgSp:getPositionY()+10))
    self.bgLayer:addChild(self.refreshData.tableView,2)
    self.refreshData.tableView:setMaxDisToBottomOrTop(320)

    self:addForbidSp(self.bgLayer,size,layerNum)

    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function tenderGetExpSmallDialog:dispose()

    self.dialogBg = nil

    self = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceWar2/allianceWar2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceWar2/allianceWar2.pvr.ccz")
    G_rp("boatImage/mainUi/activity/speedupDiscImage")
end
