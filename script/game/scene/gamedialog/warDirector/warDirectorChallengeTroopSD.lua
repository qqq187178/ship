-- 战争指挥部 试炼阵容
warDirectorChallengeTroopSD=smallDialog:new()

function warDirectorChallengeTroopSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogHeight = 900
    nc.dialogWidth = G_VisibleSizeWidth-40

    return nc
end

function warDirectorChallengeTroopSD:init(layerNum,parent,cIndex,closeCallBack)
	self.layerNum=layerNum
	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function closeHandler()
        self:close()
        if closeCallBack then
            closeCallBack()
        end
    end

    local function close()
		PlayEffect(audioCfg.mouseClick)
        closeHandler()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setScale(1.1)
    closeBtnItem:setAnchorPoint(CCPointMake(1,1))
    closeBtnItem:setPosition(ccp(self.dialogWidth-2,self.dialogHeight+5))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-13)
	self.closeBtn:setPosition(0,0)
	dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("warDirect_challengeFormationTitle"),26)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183,247,255))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    contentBg:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-55-10))
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(self.dialogWidth/2,self.dialogHeight-55)
    dialogBg:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local challengeCfg = warDirectorVoApi:getChallengeCfg(cIndex)
    local rewardTb = {challengeCfg.r,warDirectorCfg.pool[challengeCfg.winPool].pool}
    local rewardNum = {}
    for k,v in pairs(rewardTb) do
        rewardTb[k] = FormatItem(v)
        rewardNum[k] = SizeOfTable(rewardTb[k])
    end
    local iconHeight = 70
    local normalHeight = G_getLS(135,155)
    local oneRowNum = 4
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 3
        elseif fn=="tableCellSizeForIndex" then
            local cellHeight = 35
            if idx==2 then
                cellHeight = 550
            else
                cellHeight = cellHeight + math.ceil(rewardNum[idx+1]/oneRowNum)*normalHeight
            end
            return CCSizeMake(bgWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local index = idx+1
            local cellHeight = 35
            if idx==2 then
                cellHeight = 550
            else
                cellHeight = cellHeight + math.ceil(rewardNum[index]/oneRowNum)*normalHeight
            end
            
            local rewardTitleBg = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
            rewardTitleBg:setAnchorPoint(ccp(0,1))
            rewardTitleBg:setPosition(10,cellHeight)
            cell:addChild(rewardTitleBg)

            local rewardTitleStr = getlocal("alienWeapon_explore_boss_detail_reward")
            if index==2 then
                rewardTitleStr = getlocal("check_point_drop_detail")
            elseif index==3 then
                rewardTitleStr = getlocal("alliance_challenge_enemy_info")
            end
            local rewardTitleLb = GetTTFLabelWrap(rewardTitleStr,G_getLS(23,18),CCSizeMake(rewardTitleBg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            rewardTitleLb:setAnchorPoint(ccp(0,0.5))
            rewardTitleLb:setPosition(15,rewardTitleBg:getContentSize().height/2)
            rewardTitleBg:addChild(rewardTitleLb)

            if index==1 or index==2 then
                local itemTb = rewardTb[index]
                local posXTb = G_getIconSequencePosx(1,135,45,oneRowNum)
                local posY = rewardTitleBg:getPositionY()-rewardTitleBg:getContentSize().height-15
                for k,v in pairs(itemTb) do
                    v.num = nil
                    local iconSp = G_getItemIcon(v,iconHeight,true,self.layerNum+1)
                    iconSp:setAnchorPoint(ccp(0,1))
                    iconSp:setPosition(posXTb[(k-1)%oneRowNum+1],posY)
                    iconSp:setTouchPriority(-(self.layerNum-1)*20-4)
                    cell:addChild(iconSp)

                    local nameLb = GetTTFLabelWrap(v.name,G_getLS(20,16),CCSizeMake(135,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    nameLb:setAnchorPoint(ccp(0.5,1))
                    nameLb:setPosition(iconSp:getPositionX()+iconHeight/2,iconSp:getPositionY()-iconHeight-5)
                    cell:addChild(nameLb)

                    if k%oneRowNum==0 then
                        posY = posY - normalHeight + 5
                    end
                end
            else
                local troop = warDirectorVoApi:getChallengeTroopData(cIndex)
                if troop.heroList then
                    heroVoApi:setHeroListForDisplay(1004, troop.heroList)
                end
                local troopBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
                troopBg:setContentSize(CCSizeMake(616,rewardTitleBg:getPositionY()-rewardTitleBg:getContentSize().height-15))
                troopBg:setAnchorPoint(ccp(0.5,1))
                troopBg:setPosition(bgWidth/2,rewardTitleBg:getPositionY()-rewardTitleBg:getContentSize().height-15)
                troopBg:setScale(0.95)
                cell:addChild(troopBg)
                local function switchTab(flag)
                    self.currentShow=flag+1
                end
                G_addSelectTankLayer(1004,troopBg,self.layerNum,switchTab,nil,nil,true,troopBg:getContentSize().height-5)
                if troop and troop.troops then
                    G_updateSelectTankLayer(1004,troopBg,self.layerNum,1,troop.troops,troop.hero)
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(bgWidth,bgHeight-10),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-12)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    contentBg:addChild(listTv,2)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function warDirectorChallengeTroopSD:dispose()

    heroVoApi:setHeroListForDisplay(1004, nil)

    self.dialogHeight=nil
    self.dialogWidth=nil

    self = nil

end

