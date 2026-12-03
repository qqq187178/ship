-- 异星宝石分解面板
alienStoneComposeRewardSmallDialog=smallDialog:new()

function alienStoneComposeRewardSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogHeight=G_VisibleSizeHeight-450
    nc.dialogWidth=G_VisibleSizeWidth-40

    return nc
end

function alienStoneComposeRewardSmallDialog:init(layerNum,showStoneData,tenLevelPrompt,showReward)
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
        self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setScale(1.1)
    closeBtnItem:setAnchorPoint(CCPointMake(1,1))
    closeBtnItem:setPosition(ccp(self.dialogWidth-2,self.dialogHeight+5))
	
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
	self.closeBtn:setPosition(0,0)
	dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("aw_stone_compose_result"),26)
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

    local selectBg =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    selectBg:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-80))
    selectBg:ignoreAnchorPointForPosition(false)
    selectBg:setAnchorPoint(ccp(0.5,1))
    selectBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-60))
    dialogBg:addChild(selectBg)

    if showStoneData then
        -- 整理宝石数据
        local showStoneTb = {} 
        for k,v in pairs(showStoneData) do
            showStoneTb[k] = {}
            for kk,vv in pairs(v) do
                if type(vv)=="table" then
                    local vo = {}
                    vo.num = 1
                    vo.level = 10
                    vo.tid = kk
                    vo.id = vv[1]
                    vo.s = vv[2]
                    vo.e = vv[3]
                    table.insert(showStoneTb[k],vo)
                else
                    table.insert(showStoneTb[k],{id=kk,num=vv})
                end
            end
            local stoneCfg = alienStoneCfg.main
            -- 排序 高级宝石在上面
            local function sortAsc(a, b)
                if a and b and stoneCfg[a.id].sort and stoneCfg[b.id].sort then
                    return stoneCfg[a.id].sort < stoneCfg[b.id].sort
                end
            end
            table.sort(showStoneTb[k],sortAsc)

            if k==2 and showReward then
                for kk,vv in pairs(showReward) do
                    table.insert(showStoneTb[k],vv)
                end
            end
        end

        -- 一行显示5个宝石
        local oneRowNum = 5
        local tvWidth = selectBg:getContentSize().width-10
        local tvHeight = {(selectBg:getContentSize().height-80)/2,(selectBg:getContentSize().height-80)/2}
        if showStoneTb[1] and SizeOfTable(showStoneTb[1])<=0 then
            showStoneTb[1] = nil
            tvHeight[2] = selectBg:getContentSize().height-80
        else
            -- 没有失败的
            if showStoneTb[2] and SizeOfTable(showStoneTb[2])<=0 then
                tvHeight[1] = selectBg:getContentSize().height-80
                showStoneTb[2] = nil
            end
        end
        local cellHeight = 125
        local iconSclae = 1
        local posY = selectBg:getContentSize().height
        for k,v in pairs(showStoneTb) do

            local titleBgSp = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
            titleBgSp:setAnchorPoint(ccp(0.5,1))
            titleBgSp:setPosition(ccp(selectBg:getContentSize().width/2,posY))
            selectBg:addChild(titleBgSp)

            local smallTitleLb = GetTTFLabel(getlocal("aw_stone_compose_result_"..k),20)
            smallTitleLb:setAnchorPoint(ccp(0.5,0.5))
            smallTitleLb:setPosition(ccp(titleBgSp:getContentSize().width/2,titleBgSp:getContentSize().height/2))
            titleBgSp:addChild(smallTitleLb)
            if k==1 then
                smallTitleLb:setColor(ccc3(75,226,125))
            else
                smallTitleLb:setColor(ccc3(249,78,65))
            end

            posY = posY - titleBgSp:getContentSize().height - 5

            local function clickIconFunc()
                
            end
            -- 显示宝石数量
            local showStoneNum = SizeOfTable(v)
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
                        if v[stoneIdx] then
                            
                            local stoneVo = v[stoneIdx]
                            local iconSp
                            if stoneVo.type=="aj" then
                                iconSp = G_getItemIcon(stoneVo)
                                local numLb = GetTTFLabel("x"..FormatNumber(stoneVo.num),18)
                                numLb:setAnchorPoint(ccp(1,0))
                                numLb:setPosition(ccp(iconSp:getContentSize().width-5,5))
                                iconSp:addChild(numLb)
                            else
                                local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(stoneVo.id)
                                local hideNum = nil
                                if stoneVo.tid~=nil then
                                    hideNum = true
                                end
                                iconSp = alienWeaponStoneVoApi:getStoneIcon(clickIconFunc,stoneVo,hideNum)
                            end
                            iconSp:setAnchorPoint(ccp(0,0.5))
                            iconSp:setScale(iconSclae)
                            iconSp:setPosition(ccp(12+(iconSp:getContentSize().width*iconSclae+15)*(sIdx-1),cellHeight-5-iconSp:getContentSize().height*iconSclae/2))
                            iconSp:setTag(1000+stoneIdx)
                            iconSp:setTouchPriority(-(layerNum-1)*20-3)
                            cell:addChild(iconSp,2)

                            if stoneVo.type~="aj" then
                                local iconBgSp = CCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png")
                                iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSclae/2,iconSp:getPositionY())
                                iconBgSp:setScale(iconSclae)
                                cell:addChild(iconBgSp,1)
                            end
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
            local stoneTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(tvWidth,tvHeight[k]),nil)
            stoneTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
            stoneTv:setAnchorPoint(ccp(0,0))
            stoneTv:setPosition(ccp(5,posY-tvHeight[k]))
            stoneTv:setMaxDisToBottomOrTop(80)
            selectBg:addChild(stoneTv,2)

            posY = posY - tvHeight[k] - 5
        end
    end

    if tenLevelPrompt==true then
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("aw_stone_compose_bag_full_1"),nil,layerNum+1)
    end

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function alienStoneComposeRewardSmallDialog:dispose()

    self.dialogHeight=nil
    self.dialogWidth=nil

    self = nil
end

