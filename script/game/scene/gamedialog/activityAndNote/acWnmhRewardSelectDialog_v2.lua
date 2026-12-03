-- 万能魔盒 道具选择弹板（配置2 异星武器选择）
acWnmhRewardSelectDialog_v2=smallDialog:new()

function acWnmhRewardSelectDialog_v2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.selectItemIndex = nil -- 选中的物品信息
    spriteController:addPlist("public/alienWeapon/alienWeaponImage.plist")
    spriteController:addTexture("public/alienWeapon/alienWeaponImage.pvr.ccz")    
    return nc
end

function acWnmhRewardSelectDialog_v2:init(bgSrc, size, isuseami, layerNum, sid, closeCallBack)
    
    self.isUseAmi=isuseami
    self.layerNum=layerNum
    self.sid=sid -- 当前选中的品质分组
    self.cellHight = 190

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local vo=acWnmhVoApi:getAcVo()
    local curGroupCfg = vo.acCfg.groupList[self.sid]
    self.copyRewardCount = #vo.acCfg.copyRewardList[self.sid] or 0
    self.copyRewardList = vo.acCfg.copyRewardList[self.sid]
    -- 玩家异星武器数据
    self.aweaponData = alienWeaponVoApi:getWeaponListForShow()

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
    local titleStr = getlocal("ac_wnmh_titleLb_"..curGroupCfg.quality.."_v2")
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

    local desc = GetTTFLabelWrap(getlocal("ac_wnmh_lb_4_v2"),strSize2+2,CCSizeMake(dialogBg:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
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
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgSize.width-20,blackBg:getContentSize().height-5),nil)
    self.tv1:setPosition(ccp(10,5))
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
    local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    topforbidSp:setTouchPriority(-(layerNum-1)*20-4)
    topforbidSp:setAnchorPoint(ccp(0,0))
    topforbidSp:setContentSize(CCSize(self.bgSize.width,G_VisibleSizeHeight))
    topforbidSp:setPosition(0,blackBg:getPositionY()+blackBg:getContentSize().height)
    dialogBg:addChild(topforbidSp)
    topforbidSp:setVisible(false)


    local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    bottomforbidSp:setTouchPriority(-(layerNum-1)*20-4)
    bottomforbidSp:setContentSize(CCSize(self.bgSize.width,G_VisibleSizeHeight))
    bottomforbidSp:setAnchorPoint(ccp(0,1))
    bottomforbidSp:setPosition(0,blackBgPosY)
    dialogBg:addChild(bottomforbidSp)
    bottomforbidSp:setVisible(false)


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

function acWnmhRewardSelectDialog_v2:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    
    if fn=="numberOfCellsInTableView" then
        return math.ceil(self.copyRewardCount/4) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_getW(self.bgLayer) - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function showInfo(a, b, tag)
            if tag then
                local selectData = self.copyRewardList[tag]
                local selectReward=FormatItem(selectData.needProp)[1]
                local selectWeaponData = self:getWeaponData(selectReward.key)

                if selectWeaponData == nil then -- 没拥有完整异星武器并且选中时候的提示
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wnmh_lb_5_v2"),30)
                    do return end
                end
                if tag == self.selectItemIndex then -- 取消选中
                    self.selectItemIndex = nil
                else 
                    self.selectItemIndex = tag
                end
                local recordPoint = self.tv1:getRecordPoint()
                self.tv1:reloadData()
                self.tv1:recoverToRecordPoint(recordPoint)
            end
        end

        local midW1 = 20
        local itemWidth = 100
		local sx=G_getCenterSx(G_getW(self.bgLayer) - 20, itemWidth, 4, midW1)

        for i = 1, 4 do
            local cellIndex = idx * 4 + i
            local rewardData = self.copyRewardList[cellIndex]
            if rewardData then
                local posX = sx + (i-1)*(itemWidth + midW1)
				local posY = self.cellHight/2
                
                local reward=FormatItem(rewardData.needProp)[1]
                local weaponCfg = alienWeaponVoApi:getWeaponCfgById(reward.key) -- 异星武器的配置

                local singleWeaponData = self:getWeaponData(reward.key)
                local hasOwnedWeaponFragmentNum = alienWeaponVoApi:getWeaponFragmentNumById(weaponCfg.fragment) -- 异星武器碎片数量


                -- 武器图标
                local function showDetailDialog(tag)
                      if self.tv1:getScrollEnable()==true and self.tv1:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            if singleWeaponData == nil then
                                local weaponVo = {id=reward.key,lv=0,sLv=0}
                                smallDialog:showAlienWeaponInfoDialog(CCSizeMake(600,700),true,self.layerNum+1,weaponVo)
                            else
                                alienWeaponVoApi:showAlienWeaponDetailDialog(self.layerNum+1,tag,self)
                            end

                      end
                end
                -- local weaponIcon = alienWeaponVoApi:getWeaponIcon(reward.key, showDetailDialog,nil,nil,false)
                local weaponIcon = alienWeaponVoApi:getWeaponIcon(reward.key, showDetailDialog,true,nil,false)
                if weaponIcon then
                    weaponIcon:setTouchPriority(((-(self.layerNum-1)*20-3)))
                    weaponIcon:setAnchorPoint(ccp(0.5, 0.5))
                    weaponIcon:setPosition(ccp(posX, posY))
                    weaponIcon:setScale(itemWidth/G_getW(weaponIcon))
                    cell:addChild(weaponIcon)
                end

                -- 选择框
                G_addScale9Sp(cell, ccp(posX + 28, posY + 35), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(40, 40), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=showInfo, layerNum=self.layerNum, tag=rewardData.index, touchNum=4} )
                G_addSp(cell, ccp(posX + 36, posY + 45), "ac_yhhz_gou_bkg.png", {anchorCcp=ccp(0.5, 0.5)})
                if self.selectItemIndex == rewardData.index then -- 选中的
                    G_addSp(cell, ccp(posX + 36, posY + 45), "ac_yhhz_gou.png", {anchorCcp=ccp(0.5, 0.5)})
                end

                
                -- 数量标签
                local ownNum = 0
                if hasOwnedWeaponFragmentNum then
                    ownNum = hasOwnedWeaponFragmentNum
                end

                if singleWeaponData == nil then -- 没完整徽章
                    local numLb = GetTTFLabelWrap(getlocal("inownStr"),strSize2,CCSizeMake(80, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    numLb:setAnchorPoint(ccp(0.5, 0.5))
                    numLb:setPosition(posX, 15)
                    numLb:setColor(G_notOwnedColor)
                    cell:addChild(numLb)
                else
                    -- 碎片小角标
                    local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
                    fragmentSp:setAnchorPoint(ccp(1, 0.5))
                    fragmentSp:setPosition(posX - 3, 15)
                    fragmentSp:setScale(0.6)
                    cell:addChild(fragmentSp)
                    -- 碎片数量
                    local numLbOwn = GetTTFLabelWrap(ownNum,strSize2,CCSizeMake(40, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter) -- 拥有的碎片数
                    numLbOwn:setAnchorPoint(ccp(0, 0.5))
                    numLbOwn:setPosition(posX, 15)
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

function acWnmhRewardSelectDialog_v2:getWeaponData(awId)
    local weaponData = nil
    for i = 1, #self.aweaponData do
        if self.aweaponData[i].id == awId then
            weaponData = self.aweaponData[i]
            break
        end
    end
    return weaponData
end

function acWnmhRewardSelectDialog_v2:dispose()
    self.selectItemIndex = nil
    self.sid = nil
    self.cellHight = nil
    self.bgSize = nil
    self.copyRewardCount = nil
    self.copyRewardList = nil
    self.aweaponData = nil
    self.tv1 = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
    spriteController:removePlist("public/alienWeapon/alienWeaponImage.plist")
    spriteController:removeTexture("public/alienWeapon/alienWeaponImage.pvr.ccz")
end


