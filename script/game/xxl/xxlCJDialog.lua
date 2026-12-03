xxlCJDialog=smallDialog:new()

function xxlCJDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/serverCompetition/serverCompetitionImage.plist")
    return nc
end

function xxlCJDialog:init(layerNum)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(590,600)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self:show()

    -- 背景遮罩
    local function touchLuaSpr()
        self:close()  
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height-65))
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-50))
    self.bgLayer:addChild(blackBg)

    self.rwdList = sxrpgCfg.achieveList
    self.rwdNum = SizeOfTable(self.rwdList)

    self.tvWidth = blackBg:getContentSize().width-10
    self.tvHeight = blackBg:getContentSize().height-10
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(5,5))
    blackBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("miniGame_targetReward"),G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-23))
    dialogBg:addChild(titleLb)

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)
end


function xxlCJDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.rwdNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvWidth,150)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local drawTb=xxlMag:ins().cjTb
        print(drawTb,"drawTb...", idx)
        G_dayin(drawTb)
        local cfg = self.rwdList[idx+1]
        local proIdx=drawTb[idx+1]+1
        local isOver=false
        if proIdx>#cfg then
            isOver=true
            proIdx=#cfg
        end
        local taskCfg = self.rwdList[idx+1][proIdx]
        local maxChapter=xxlMag:ins().hlayer
        local ljGameNum=xxlMag:ins().ljGameNum
        local ljChapterNum=xxlMag:ins().ljChapterNum
        local curNumTb={ljGameNum, maxChapter, ljChapterNum}

        local curNum=curNumTb[idx+1]
        local maxNum=taskCfg.needNum
        local canDraw=false
        if curNum>=maxNum and isOver==false then
            canDraw=true
        end

        local bgWidth = self.tvWidth
        local bgHeight = 144

        local bgPicName = "serverCompete_cell_other.png"
        if canDraw==false then
            bgPicName = "serverCompete_cell_my.png"
        end

        local bgSp =LuaCCScale9Sprite:createWithSpriteFrameName(bgPicName,CCRect(45,45,10,10),function()end)
        bgSp:setContentSize(CCSizeMake(bgWidth-6,bgHeight))
        bgSp:setAnchorPoint(ccp(0.5,0.5))
        bgSp:setPosition(bgWidth/2,75)
        cell:addChild(bgSp,1)

        local posX = 20
        local descLb = GetTTFLabelWrap(getlocal("xxl_cj_task"..(idx+1),{curNum, maxNum}),G_t4,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(posX,bgHeight/2)
        bgSp:addChild(descLb,1)

        local function listBtnCallback()
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if curNum<maxNum then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroTrial_email_fail"),30)
                    do return end
                end
                local function requestCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        xxlMag:ins():updateData(sData.data.sxrpg)
                        
                        local reward = {u={{gems=taskCfg.gems,index=1}}}
                        reward = FormatItem(reward)
                        for k,obj in pairs(reward) do
                            G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                        end
                        G_showRewardTip(reward,true)
                        if self.bgLayer and self.tv then
                            local recordPoint=self.tv:getRecordPoint()
                            self.tv:reloadData()
                            self.tv:recoverToRecordPoint(recordPoint)
                        end

                        self.tv:reloadData()
                    end
                end
                socketHelper:sxrpg_getCJDraw(idx+1, proIdx, requestCallBack)
            end
        end
        local btnStr = getlocal("daily_scene_get")
        if isOver==true then
            btnStr = getlocal("activity_wanshengjiedazuozhan_complete")
        end
        local btnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",listBtnCallback,nil,btnStr,25)
        btnItem:setScale(0.8)
        btnItem:setAnchorPoint(ccp(1,0.5))
        btnItem:setPosition(bgWidth-posX,bgHeight/2)
        local btnMenu=CCMenu:createWithItem(btnItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        bgSp:addChild(btnMenu,1)

        if isOver==true or canDraw==false then
            btnItem:setEnabled(false)
        end

        local gemsSp = CCSprite:createWithSpriteFrameName("resourse_normal_gem.png")
        gemsSp:setAnchorPoint(ccp(1,0.5))
        gemsSp:setPosition(btnItem:getPositionX()-btnItem:getContentSize().width*0.8-30,bgHeight/2)
        bgSp:addChild(gemsSp,1)

        local numLb = GetTTFLabel("x"..FormatNumber(taskCfg.gems or 0),G_t5)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(gemsSp:getContentSize().width-5,5)
        gemsSp:addChild(numLb,1)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end

function xxlCJDialog:dispose()

    self.bgLayer = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/serverCompetition/serverCompetitionImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/serverCompetition/serverCompetitionImage.pvr.ccz")
end