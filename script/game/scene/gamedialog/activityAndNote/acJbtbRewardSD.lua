-- 活动(jbtb) 奖励预览小面板
acJbtbRewardSD=smallDialog:new()
function acJbtbRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 540
    nc.dialogHeight = 700
    return nc
end

function acJbtbRewardSD:init(layerNum)
    self.layerNum = layerNum
    local appear = acJbtbVoApi:getAppear()
    local descLb=GetTTFLabelWrap(getlocal("acjbtb_view_desc"),G_t15,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.dialogHeight = self.dialogHeight + descLb:getContentSize().height + 20
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)

    local titleLb=GetTTFLabel(getlocal("acjbtb_view_title"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(10,self.dialogHeight-60)
    self.bgLayer:addChild(descLb)
    
    local blackBgW = self.dialogWidth-4
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setContentSize(CCSize(blackBgW,descLb:getPositionY() - descLb:getContentSize().height - 40))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(ccp(self.dialogWidth/2,30))
    self.bgLayer:addChild(blackBg)
    
    local tv
    local cellH = 530
    local bigLocation = acJbtbVoApi:getBigLocation()
    local function checkTvScroll()
        if tv and tv:getScrollEnable() == true and tv:getIsScrolled() == false then
            return true
        else
            return false
        end
    end
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return acJbtbVoApi:getPoolCfgNum()
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(blackBgW,cellH)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local bg=CCSprite:createWithSpriteFrameName("acjbtb_circle_v"..appear..".png")
            bg:setAnchorPoint(ccp(0.5,0.5))
            bg:setPosition(ccp(blackBgW*0.5,235))
            cell:addChild(bg)
            bg:setScale(3.3)

            local titleBg=CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
            titleBg:setAnchorPoint(ccp(0.5,1))
            titleBg:setPosition(ccp(blackBgW*0.5,cellH-10))
            cell:addChild(titleBg)

            local poolCfg,typeId = acJbtbVoApi:getPoolCfgById(idx+1)
            local rewardTb=FormatItem(poolCfg,nil,true)

            local titleLb = GetTTFLabel(getlocal("acjbtb_view_p"..typeId),G_t5)
            titleLb:setAnchorPoint(ccp(0.5,0.5))
            titleLb:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2)
            titleBg:addChild(titleLb)
            
            local showIndex
            local cardSpace = 160
            local cardx,cardy
            local posY = titleBg:getPositionY() - titleBg:getContentSize().height - 8
            for i=0,2 do
                for j=1,3 do
                    showIndex = i * 3 + j
                    local reward=rewardTb[showIndex]
                    if reward then
                        cardx = blackBgW*0.5 - cardSpace + (j-1) * cardSpace
                        cardy = posY - cardSpace * 0.5 - i * cardSpace
                        local iconSize,showNum = 90,true
                        local cardSp = CCSprite:createWithSpriteFrameName("acjbtb_card_v"..appear.."_0.png")
                        if reward.type == "jbtb" and reward.key == "double" then
                            iconSize = cardSp:getContentSize().width
                            showNum = false
                        end
                        local icon = G_getItemIcon(reward,iconSize,true,self.layerNum,checkTvScroll)
                        icon:setTouchPriority(-(self.layerNum-1)*20-3)
                        icon:setPosition(getCenterPoint(cardSp))
                        cardSp:addChild(icon)
                        G_showPropDetail2(reward.key,icon,nil,nil,self.layerNum,nil,0,reward.type,-(self.layerNum-1)*20-4)
                        if showNum == true then
                            local numLb=GetTTFLabel("x"..FormatNumber(reward.num),G_getLS(20,18))
                            numLb:setAnchorPoint(ccp(1,0))
                            numLb:setPosition(icon:getPositionX()+35,icon:getPositionY()-35)
                            cardSp:addChild(numLb)
                        end
                        cardSp:setScale(0.9)
                        cardSp:setAnchorPoint(ccp(0.5,0.5))
                        cardSp:setPosition(ccp(cardx,cardy))
                        cell:addChild(cardSp)
                        if bigLocation and bigLocation == showIndex then
                            local bigIcon = CCSprite:createWithSpriteFrameName("acjbtb_bigReward.png")
                            bigIcon:setAnchorPoint(ccp(0.5,0.5))
                            bigIcon:setPosition(ccp(cardSp:getContentSize().width-30,cardSp:getContentSize().height-35))
                            cardSp:addChild(bigIcon,2)
                        end
                    end
                end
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
    tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(blackBgW,blackBg:getContentSize().height),nil)
    tv:setTableViewTouchPriority(-(layerNum-1)*20-5)
    tv:setPosition(ccp(0,0))
    blackBg:addChild(tv,2)
    tv:setMaxDisToBottomOrTop(120)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2), close)
    topForbidSp:setContentSize(CCSizeMake(self.dialogWidth,(G_VisibleSizeHeight - self.dialogHeight)/2 + self.dialogHeight-blackBg:getPositionY()-blackBg:getContentSize().height))
    topForbidSp:setTouchPriority(-(layerNum - 1) * 20 - 6)
    topForbidSp:setAnchorPoint(ccp(0.5,0))
    topForbidSp:setPosition(self.dialogWidth/2,blackBg:getPositionY()+blackBg:getContentSize().height)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2), close)
    bottomForbidSp:setContentSize(CCSizeMake(self.dialogWidth,(G_VisibleSizeHeight - self.dialogHeight)/2+blackBg:getPositionY()))
    bottomForbidSp:setTouchPriority(-(layerNum - 1) * 20 - 6)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(self.dialogWidth/2,blackBg:getPositionY())
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function acJbtbRewardSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.dialogWidth = nil
    self.dialogHeight = nil
    self = nil
end




