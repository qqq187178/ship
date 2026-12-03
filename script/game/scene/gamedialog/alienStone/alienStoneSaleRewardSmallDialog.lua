-- 异星宝石分解获得面板
alienStoneSaleRewardSmallDialog=smallDialog:new()

function alienStoneSaleRewardSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogHeight=G_VisibleSizeHeight-600
    nc.dialogWidth=G_VisibleSizeWidth-40

    return nc
end

function alienStoneSaleRewardSmallDialog:init(layerNum,okCallBack,saleStoneData)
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
    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setScale(1.1)
    closeBtnItem:setAnchorPoint(CCPointMake(1,1))
    closeBtnItem:setPosition(ccp(self.dialogWidth-2,self.dialogHeight+5))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
	self.closeBtn:setPosition(0,0)
	dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("aw_stone_sale_reward"),26)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183,247,255))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local selectBg =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    selectBg:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-145))
    selectBg:ignoreAnchorPointForPosition(false)
    selectBg:setAnchorPoint(ccp(0.5,1))
    selectBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-55))
    dialogBg:addChild(selectBg)

    if saleStoneData then
        -- 整理宝石数据
        local showStoneTb = {} 
        for k,v in pairs(saleStoneData) do
            local vo = G_clone(alienWeaponStoneVoApi:getStoneVoById(k))
            if vo then
                vo.num = v
                table.insert(showStoneTb,vo)
            end
            local stoneCfg = alienStoneCfg.main
            -- 排序 高级宝石在上面
            local function sortAsc(a, b)
                if a and b and stoneCfg[a.id].sort and stoneCfg[b.id].sort then
                    return stoneCfg[a.id].sort < stoneCfg[b.id].sort
                end
            end
            table.sort(showStoneTb,sortAsc)
        end

        -- 一行显示5个宝石
        local oneRowNum = 5
        local tvWidth = selectBg:getContentSize().width-10
        local tvHeight = selectBg:getContentSize().height-60
        local cellHeight = 135
        local iconSclae = 1

        local function clickIconFunc()
            
        end
        -- 显示宝石数量
        local showStoneNum = SizeOfTable(showStoneTb)
        -- 显示宝石tv
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return math.ceil(showStoneNum/oneRowNum)
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(tvWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local stoneVo
                for sIdx=1,oneRowNum do
                    local stoneIdx = idx*oneRowNum+sIdx
                    if showStoneTb[stoneIdx] then
                        local stoneVo = showStoneTb[stoneIdx]
                        local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(stoneVo.id)

                        -- local hideNum = nil
                        -- if stoneVo.tid~=nil then
                        --     hideNum = true
                        -- end
                        local iconSp = alienWeaponStoneVoApi:getStoneIcon(clickIconFunc,stoneVo)
                        iconSp:setAnchorPoint(ccp(0,0.5))
                        iconSp:setScale(iconSclae)
                        iconSp:setPosition(ccp(12+(iconSp:getContentSize().width*iconSclae+15)*(sIdx-1),cellHeight/2+15))
                        iconSp:setTag(1000+stoneIdx)
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                        cell:addChild(iconSp,2)

                        local numLb = tolua.cast(iconSp:getChildByTag(12),"CCLabelTTF")
                        if numLb then
                            numLb:setAnchorPoint(ccp(0.5,1))
                            numLb:setPosition(iconSp:getContentSize().width/2,-2)
                        end

                        local iconBgSp = CCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png")
                        iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSclae/2,iconSp:getPositionY())
                        iconBgSp:setScale(iconSclae)
                        cell:addChild(iconBgSp,1)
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
        local stoneTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(tvWidth,tvHeight),nil)
        stoneTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
        stoneTv:setAnchorPoint(ccp(0,0))
        stoneTv:setPosition(ccp(5,selectBg:getContentSize().height-5-tvHeight))
        stoneTv:setMaxDisToBottomOrTop(80)
        selectBg:addChild(stoneTv,2)
    end

    
    local saleGetLb = GetTTFLabel(getlocal("aw_stone_sale_reward")..": ",23)
    saleGetLb:setAnchorPoint(ccp(0,0.5))
    saleGetLb:setPosition(15,saleGetLb:getContentSize().height/2+15)
    selectBg:addChild(saleGetLb)

    local getStive,getCrystal = alienWeaponStoneVoApi:getSaleReward(saleStoneData)

    local stiveSp = CCSprite:createWithSpriteFrameName("alien_stone_prop_1.png")
    stiveSp:setAnchorPoint(ccp(0,0.5))
    stiveSp:setPosition(saleGetLb:getPositionX()+saleGetLb:getContentSize().width+5,saleGetLb:getPositionY())
    selectBg:addChild(stiveSp)
    local resScale = 50/stiveSp:getContentSize().height
    stiveSp:setScale(resScale)

    local stiveNumLb = GetTTFLabel("x"..FormatNumber(getStive),23)
    stiveNumLb:setAnchorPoint(ccp(0,0.5))
    stiveNumLb:setPosition(stiveSp:getPositionX()+stiveSp:getContentSize().width*resScale,stiveSp:getPositionY())
    selectBg:addChild(stiveNumLb)

    local crystalSp = CCSprite:createWithSpriteFrameName("alien_stone_prop_2.png")
    crystalSp:setAnchorPoint(ccp(0,0.5))
    crystalSp:setPosition(stiveNumLb:getPositionX()+stiveNumLb:getContentSize().width+15,stiveSp:getPositionY())
    crystalSp:setScale(resScale)
    selectBg:addChild(crystalSp)

    local crystalNumLb = GetTTFLabel("x"..FormatNumber(getCrystal),23)
    crystalNumLb:setAnchorPoint(ccp(0,0.5))
    crystalNumLb:setPosition(crystalSp:getPositionX()+crystalSp:getContentSize().width*resScale,stiveSp:getPositionY())
    selectBg:addChild(crystalNumLb)
    
    local function okHandler()
        self:close()
        okCallBack()
    end
    local okItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",okHandler,nil,getlocal("decompose"),25)
    okItem:setPosition(ccp(self.dialogWidth/2+100,45))
    okItem:setScale(0.75)

    local cancleItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",close,nil,getlocal("cancel"),25)
    cancleItem:setPosition(ccp(self.dialogWidth/2-100,45))
    cancleItem:setScale(0.75)

    local btnMenu = CCMenu:createWithItem(okItem)
    btnMenu:addChild(cancleItem)
    btnMenu:setPosition(ccp(0,0))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    dialogBg:addChild(btnMenu)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function alienStoneSaleRewardSmallDialog:dispose()

    self.dialogHeight=nil
    self.dialogWidth=nil

    self = nil
end

