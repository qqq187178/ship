-- 任务形象解锁道具获取途径弹板
function smallDialog:showPlayerPhotoGetSD(params)
      local sd=smallDialog:new()
      local dialog=sd:initPlayerPhotoGetSD(params)
      return sd
end
function smallDialog:initPlayerPhotoGetSD(params)
    local layerNum = params.layerNum
    self.layerNum=layerNum
    self.isTouch=true
    self.isUseAmi=true
    self.wayTb = params.wayTb or {}
    local function touchHandler()
    
    end
    bgSrc = "newUI_bkg17.png"
    size = CCSizeMake(540, 400)
    inRect = CCRect(266, 60, 1, 1)
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    G_addSp(dialogBg, ccp(size.width*0.5, size.height-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=0})

    local item = params.needItem
    local curNum = params.ownNum or bagVoApi:getItemNumId(item.id)
    local needNum=item.num

    local function touchDialog()
      
    end

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()
    
    local titleLb = GetTTFLabel(getlocal("ac_ann6_toget_title"),22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-22))
    dialogBg:addChild(titleLb)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width-12,size.height-closeBtnItem:getContentSize().height-10))
    dialogBg:addChild(self.closeBtn)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local LbY = 530
    local iconHeight = 80
    -- 道具信息
    local icon = G_getItemIcon(item,80,true,layerNum)
    icon:ignoreAnchorPointForPosition(false)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setPosition(ccp(80,self.bgSize.height-70))
    icon:setIsSallow(false)
    icon:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(icon,1)


    local propNameLb=GetTTFLabelWrap(item.name,20,CCSize(300, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    propNameLb:setPosition(icon:getPositionX()+iconHeight/2+30,self.bgSize.height-70)
    propNameLb:setAnchorPoint(ccp(0,1));
    self.bgLayer:addChild(propNameLb)

    local propNumLb = GetTTFLabelWrap(getlocal("propOwned")..curNum.."/"..needNum,20,CCSize(300, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    propNumLb:setAnchorPoint(ccp(0,1))
    propNumLb:setPosition(ccp(icon:getPositionX()+iconHeight/2+30,propNameLb:getPositionY()-propNameLb:getContentSize().height-30))
    self.bgLayer:addChild(propNumLb)

    local cellNum = math.max(#self.wayTb, 1)
    
    local isMoved=false
    local cellWidth=size.width-20
    local cellHeight=130
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIdx = idx+1

            local function cellClick( ... )
                
            end
            local titleStr = getlocal("prop_noOpen")
            local subDescStr = getlocal("alliance_notOpen")
            local isUnlock=false
            local playerLv = playerVoApi:getPlayerLevel()
            local jumpKey = nil
            if #self.wayTb <= 0 then
            else
                local key = self.wayTb[cellIdx]
                local wayCfgInfo = getWayCfg[key]

                if wayCfgInfo then
                    jumpKey = wayCfgInfo.key
                    titleStr = getlocal(wayCfgInfo.wayTitle)
                    subDescStr = getlocal(wayCfgInfo.wayDesc)

                    if wayCfgInfo.switchOpenFlag == true and playerLv >= wayCfgInfo.pLevelLimit then
                        isUnlock=true
                    end
                end
            end
            local function clickEquipHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if params.callBack then
                    params.callBack()
                end

                self:goToFunc(jumpKey)
            end

            local backSprie=G_addSp(cell, ccp(10,0), "newUI_bkg19.png", {anchorCcp=ccp(0,0)} )
            local nameLb=G_addLb(backSprie, ccp(10, G_getH(backSprie)-22), titleStr, 20, {anchorCcp=ccp(0,0.5)})

            local subDescLb=GetTTFLabelWrap(subDescStr,20,CCSize(G_getW(backSprie)-120, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            subDescLb:setPosition(ccp(10,G_getH(backSprie)*0.35))
            subDescLb:setAnchorPoint(ccp(0,0.5));
            backSprie:addChild(subDescLb)
            
            
            local addH = G_getLS(0, -20)
            if isUnlock==true then
                local equipBtn=GetButtonItem("newUI_goto.png","newUI_goto.png","newUI_goto.png",clickEquipHandler,11,nil,0)
                local equipMenu=CCMenu:createWithItem(equipBtn)
                equipMenu:setAnchorPoint(ccp(0.5,0.5))
                equipMenu:setPosition(backSprie:getContentSize().width-50,G_getH(backSprie)*0.35)
                equipMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                backSprie:addChild(equipMenu,1)
            else
                local unlockStr="backstage30655"
                local lockLb=GetTTFLabel(getlocal(unlockStr),20)
                lockLb:setPosition(backSprie:getContentSize().width-25,G_getH(backSprie)*0.35)
                lockLb:setAnchorPoint(ccp(1,0.5));
                backSprie:addChild(lockLb)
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
    
    local tvH=G_getPy(icon)-100-20-25
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(size.width-10, tvH),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-5)
    self.refreshData.tableView:setAnchorPoint(ccp(0,0))
    self.refreshData.tableView:setPosition(0,25)
    self.bgLayer:addChild(self.refreshData.tableView,2)

    self:addForbidSp(self.bgLayer,size,layerNum)

    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function smallDialog:goToFunc(jumpKey)
    if not jumpKey then
        do return end
    end
    if jumpKey == "mechaGame" then
        self:close()
        G_closeAllCommonDialog()
        mechaGameVoApi:showMainDialog(3)
    end
end