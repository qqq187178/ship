-- 万能魔盒 道具选择弹板（配置3）
acWnmhRewardSelectDialog_v3=smallDialog:new()

function acWnmhRewardSelectDialog_v3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.selectItemIndex = nil -- 选中的物品信息
    spriteController:addPlist("public/alienWeapon/alienWeaponImage.plist")
    spriteController:addTexture("public/alienWeapon/alienWeaponImage.pvr.ccz")    
    return nc
end

function acWnmhRewardSelectDialog_v3:init(bgSrc, size, isuseami, layerNum, sid, closeCallBack)
    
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
    -- 玩家配件数据
    self.accessoryBagData = accessoryVoApi:getAccessoryBag() -- 仓库里面的
    self.accessoryEquipData = accessoryVoApi:getEquipedAcc() -- 已经装配的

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
    local titleStr = getlocal("ac_wnmh_titleLb_"..curGroupCfg.quality.."_v3")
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

    local desc = GetTTFLabelWrap(getlocal("ac_wnmh_lb_4_v3"),strSize2+2,CCSizeMake(dialogBg:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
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

function acWnmhRewardSelectDialog_v3:eventHandler1(handler,fn,idx,cel)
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
                local selectReward=FormatItem(selectData.needProp) -- 需要拥有的配件
                local canCopy = false
                for k, v in pairs(selectReward) do
                    -- 判断有没有这个配件（包括仓库里面的和已经装配的）
                    if canCopy == true then
                        do break end
                    end
                    -- 仓库里面的
                    if self.accessoryBagData then
                        for k1, v1 in pairs(self.accessoryBagData) do
                            if v1.type == v.id then
                                canCopy = true
                                do break end
                            end
                        end
                    end

                    -- 已装配的
                    if canCopy == false and self.accessoryEquipData then
                        for k2, v2 in pairs(self.accessoryEquipData) do
                            if canCopy == true then
                                do break end
                            end
                            for k3, v3 in pairs(v2) do
                                if canCopy == true then
                                    do break end
                                end
                                if v3.type == v.id then
                                    canCopy = true
                                    do break end
                                end
                            end
                        end
                    end
                end

                if canCopy == false then -- 没拥有完整异星武器并且选中时候的提示
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wnmh_lb_5_v3"),30)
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
                
                local reward=FormatItem(rewardData.needPropShow)[1]

                -- 配件图标
                local function checkTvScroll()
                    if self.tv1 and self.tv1:getScrollEnable()==true and self.tv1:getIsScrolled()==false then
                        return true
                    else
                        return false
                    end
                end
                local accessoryIcon, iconScale = G_getItemIcon(reward,itemWidth,true,self.layerNum+1,checkTvScroll)
                if accessoryIcon then
                    accessoryIcon:setTouchPriority(((-(self.layerNum-1)*20-3)))
                    accessoryIcon:setAnchorPoint(ccp(0.5, 0.5))
                    accessoryIcon:setPosition(ccp(posX, posY))
                    cell:addChild(accessoryIcon)
                end

                -- 选择框
                local spScale = 1.3
                local checkTouchBg = G_addScale9Sp(accessoryIcon, ccp(G_getW(accessoryIcon) - 5, 5), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(40, 40), {anchorCcp=ccp(1, 0), opacity=0, callFun=showInfo, layerNum=self.layerNum, tag=rewardData.index, touchNum=4} )
                local checkBgSp = G_addSp(accessoryIcon, ccp(checkTouchBg:getPositionX(), checkTouchBg:getPositionY()), "ac_yhhz_gou_bkg.png", {anchorCcp=ccp(1, 0), scale=spScale/iconScale})
                if self.selectItemIndex == rewardData.index then -- 选中的
                    G_addSp(accessoryIcon, ccp(checkBgSp:getPositionX() - (G_getW(checkBgSp)*spScale/2), checkBgSp:getPositionY() + (G_getH(checkBgSp)*spScale/2)), "ac_yhhz_gou.png", {anchorCcp=ccp(0.5, 0.5)})
                end

                
                -- 数量标签
                local canCopy = false
                local needAcc = FormatItem(rewardData.needProp) -- 需要拥有的配件（有其中任意一个就行）
                for k, v in pairs(needAcc) do
                    -- 判断有没有这个配件（包括仓库里面的和已经装配的）
                    -- 仓库里面的
                    if self.accessoryBagData then
                        for k1, v1 in pairs(self.accessoryBagData) do
                            if v1.type == v.id then
                                canCopy = true
                                do break end
                            end
                        end
                    end

                    -- 已装配的
                    if canCopy == false and self.accessoryEquipData then
                        for k2, v2 in pairs(self.accessoryEquipData) do
                            for k3, v3 in pairs(v2) do
                                if v3.type == v.id then
                                    canCopy = true
                                    do break end
                                end
                            end
                        end
                    end
                end
                

                -- 可不可以复制
                local lbStr = getlocal("ac_wnmh_lb_8_v3")
                local lbColor = G_notOwnedColor
                if canCopy == true then -- 可以复制
                    lbStr = getlocal("ac_wnmh_lb_9_v3")
                    lbColor = G_ownedColor
                end
                G_addWrapLb(cell, ccp(posX, 15), lbStr, strSize2, 100, {fColor=lbColor, anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center"})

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

function acWnmhRewardSelectDialog_v3:dispose()
    self.selectItemIndex = nil
    self.sid = nil
    self.cellHight = nil
    self.bgSize = nil
    self.copyRewardCount = nil
    self.copyRewardList = nil
    self.accessoryBagData = nil
    self.accessoryEquipData = nil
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


