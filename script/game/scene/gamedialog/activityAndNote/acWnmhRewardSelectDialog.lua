-- 活动万能魔盒 道具选择弹板
acWnmhRewardSelectDialog=smallDialog:new()

function acWnmhRewardSelectDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.selectItemIndex = nil -- 选中的物品信息
    
    return nc
end

function acWnmhRewardSelectDialog:init(bgSrc, size, isuseami, layerNum, sid, closeCallBack)
    
    self.isUseAmi=isuseami
    self.layerNum=layerNum
    self.sid=sid -- 当前选中的品质分组

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local vo=acWnmhVoApi:getAcVo()
    local curGroupCfg = vo.acCfg.groupList[self.sid]
    local copyRewardCount, copyRewardList = acWnmhVoApi:getMedalData(self.sid)
    self.copyRewardCount = copyRewardCount or 0
    self.copyRewardList = copyRewardList
    -- 玩家徽章数据
    self.medalData = {}
    local medals = medalVoApi:getMedalsForBag() or {}
    for j = 1, #medals do
        local medalVo = medalVoApi:getMedalVoById(medals[j])
        self.medalData[medalVo.mtype] = medalVo
    end
    -- 玩家徽章碎片数据
    self.medalFragmentData = {}
    local medalFragments = medalVoApi:getMedalFragmentForBag() or {}
    for j1 = 1, #medalFragments do
        local fragmentVo = medalVoApi:getMedalFragmentVoById(medalFragments[j1])
        self.medalFragmentData[fragmentVo.id] = fragmentVo
    end

    local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack then
            closeCallBack(self.selectItemIndex)
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local tfs = G_getLS(24,20)
    local titleStr = getlocal("ac_wnmh_titleLb_"..curGroupCfg.quality)
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorYellowPro)
    
    local strSize2 = G_getLS(20,16)

    local desc = GetTTFLabelWrap(getlocal("ac_wnmh_lb_4"),strSize2+2,CCSizeMake(dialogBg:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    desc:setAnchorPoint(ccp(0,1))
    desc:setPosition(20,dialogBg:getContentSize().height-56)
    dialogBg:addChild(desc,2)

    local blackBgPosY = 100

    -- 底下的黑背景
    local blackBgHeight = desc:getPositionY()-10-desc:getContentSize().height-blackBgPosY
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSize(self.bgSize.width-4,blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2,blackBgPosY)
    self.bgLayer:addChild(blackBg,1)

    -- tableview
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(blackBg:getContentSize().width-6,blackBg:getContentSize().height-5),nil)
    self.tv1:setPosition(ccp(3,5))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(layerNum-1)*20-5)
    blackBg:addChild(self.tv1,1)

    -- 确定
    local function touchItem(tag,object)
        if tag == 1000 then
            close()
        end
    end
    local menuItem=GetButtonItem("common_cb_btn.png","common_cb_btnDown.png","common_cb_btnDown.png",touchItem,1000,getlocal("confirm"),strSize2)
    menuItem:setEnabled(true);
    local menu=CCMenu:createWithItem(menuItem);
    menu:setPosition(ccp(self.bgLayer:getContentSize().width/2,50))
    menu:setTouchPriority(-(layerNum-1)*20-7);
    self.bgLayer:addChild(menu,3)

    local function forbidClick()
    end
    local rect2 = CCRect(0, 0, 50, 50);
    local capInSet = CCRect(20, 20, 10, 10);
    self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.topforbidSp:setTouchPriority(-(layerNum-1)*20-4)
    self.topforbidSp:setAnchorPoint(ccp(0,0))
    self.topforbidSp:setContentSize(CCSize(self.bgSize.width,G_VisibleSizeHeight))
    self.topforbidSp:setPosition(0,blackBg:getPositionY()+blackBg:getContentSize().height)


    self.bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.bottomforbidSp:setTouchPriority(-(layerNum-1)*20-4)
    self.bottomforbidSp:setContentSize(CCSize(self.bgSize.width,G_VisibleSizeHeight))
    self.bottomforbidSp:setAnchorPoint(ccp(0,1))
    self.bottomforbidSp:setPosition(0,blackBgPosY)
    dialogBg:addChild(self.topforbidSp)
    dialogBg:addChild(self.bottomforbidSp)
    self.bottomforbidSp:setVisible(false)
    self.topforbidSp:setVisible(false)

    self:show()

    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    return self.dialogLayer
    
end

function acWnmhRewardSelectDialog:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    
    if fn=="numberOfCellsInTableView" then
        return self.copyRewardCount
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        self.cellHight = 180
        tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function showInfo(param)
            if param[1] and param[2] then
                if self.medalData[param[2].key] == nil then -- 没拥有整个徽章并且选中时候的提示
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wnmh_lb_5"),30)
                    do return end
                end
                if param[1] == self.selectItemIndex then -- 取消选中
                    self.selectItemIndex = nil
                else 
                    self.selectItemIndex = param[1]
                end
                local recordPoint = self.tv1:getRecordPoint()
                self.tv1:reloadData()
                self.tv1:recoverToRecordPoint(recordPoint)
            end
        end
        
        -- 顶上的徽章名字背景
        local titleSp=CCSprite:createWithSpriteFrameName("ac_yhhz_title_bkg1.png")
        titleSp:setAnchorPoint(ccp(0.5,1))
        titleSp:setPosition(self.bgSize.width*0.5,self.cellHight - 25)
        cell:addChild(titleSp)

        -- 徽章名字
        local tmpItem = FormatItem(self.copyRewardList[idx + 1][1].needProp)[1]
        local tmpMedalCfg = medalVoApi:getMedalCfgByType(tmpItem.key)
        local nameStr = getlocal("medal_name_class"..tmpMedalCfg.nameClass)
        local nameLb = GetTTFLabelWrap(nameStr,strSize2,CCSizeMake(self.bgSize.width - 100, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0.5, 0.5))
        nameLb:setPosition(titleSp:getContentSize().width/2, titleSp:getContentSize().height/2 + 5)
        titleSp:addChild(nameLb)

        for i=1, 6 do
            local rewardData = self.copyRewardList[idx + 1][i]
            if rewardData then
                local addH = (i-1)*90

                --徽章图标下面的框
                local posBox = LuaCCSprite:createWithSpriteFrameName("medal_pos_box.png",function()end)
                posBox:setAnchorPoint(ccp(0,0.5))
                posBox:setPosition(5 + addH,self.cellHight * 0.4)
                posBox:setTouchPriority(-(self.layerNum-1)*20-5)

                
                local reward=FormatItem(rewardData.needProp)[1]

                local medalCfg = medalVoApi:getMedalCfgByType(reward.key) -- 徽章的配置

                local medalData = self.medalData[reward.key] -- 徽章数据
                local hasOwnedWholeMedal = (medalData ~= nil) -- 是否已经拥有了完整徽章
                local medalFragmentData = self.medalFragmentData[medalCfg.fragment] -- 徽章碎片数据
                local hasOwnedMedalFragment = (medalFragmentData ~= nil and medalFragmentData.num > 0) -- 是否已经拥有了徽章碎片

                -- 徽章图标
                local icon,iconScale = G_getItemIcon(reward,100,false,self.layerNum,showInfo,nil,nil,nil,{rewardData.index, reward}) -- 徽章图标
                icon:setTouchPriority(-(self.layerNum-1)*20-6)
                icon:setAnchorPoint(ccp(0.5, 0.5))
                icon:setPosition(posBox:getContentSize().width/2, posBox:getContentSize().height/2)
                
                posBox:setScale(0.6)
                posBox:addChild(icon)

                -- 哪个位置
                local posIcon = CCSprite:createWithSpriteFrameName("medal_pos_"..medalCfg.part..".png")
                if posIcon then
                    posIcon:setAnchorPoint(ccp(0,1))
                    posIcon:setPosition(10,posBox:getContentSize().height * 0.9)
                    posIcon:setScale(1.2)
                    posBox:addChild(posIcon)
                end

                -- 选择框
                G_addSp(posBox, ccp(posBox:getContentSize().width - 5, 10), "ac_yhhz_gou_bkg.png", {anchorCcp=ccp(1,0), scale=1.6})
                if self.selectItemIndex == rewardData.index then -- 选中的
                    G_addSp(posBox, ccp(posBox:getContentSize().width, 10), "ac_yhhz_gou.png", {anchorCcp=ccp(1,0)})
                end

                cell:addChild(posBox)

                
                -- 数量标签
                local ownNum = 0
                if medalFragmentData ~= nil then
                    ownNum = medalFragmentData.num
                end

                if not(hasOwnedWholeMedal) then -- 没完整徽章
                    local numLb = GetTTFLabelWrap(getlocal("inownStr"),strSize2,CCSizeMake(80, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    numLb:setAnchorPoint(ccp(0, 1))
                    numLb:setPosition(5 + addH, 35)
                    numLb:setColor(G_notOwnedColor)
                    cell:addChild(numLb)
                else
                    -- 碎片小角标
                    local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
                    fragmentSp:setAnchorPoint(ccp(1,1))
                    fragmentSp:setPosition(5 + addH + 38, 35)
                    fragmentSp:setScale(0.6)
                    cell:addChild(fragmentSp)
                    -- 碎片数量
                    local numLbOwn = GetTTFLabelWrap(ownNum,strSize2,CCSizeMake(40, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter) -- 拥有的碎片数
                    numLbOwn:setAnchorPoint(ccp(0, 1))
                    numLbOwn:setPosition(5 + addH + 40, 35)
                    numLbOwn:setColor(G_ownedColor)
                    cell:addChild(numLbOwn)
                end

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

function acWnmhRewardSelectDialog:dispose()
    self.copyRewardList=nil
end


