-- 活动云春游 第3页 奖励
acYcyDialogTab3={}

function acYcyDialogTab3:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tv = nil

	return nc
end

function acYcyDialogTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTableView()

	return self.bgLayer
end

function acYcyDialogTab3:getRewardData(rType)
    local config = acYcyVoApi:getCfg()
    local dataList = G_clone(rType==1 and config.rewardList1 or config.rewardList2)
    local function sortFunc(a,b)
        local aStatus = acYcyVoApi:getRewardStatus(rType,a.index)
        local bStatus = acYcyVoApi:getRewardStatus(rType,b.index)
        if aStatus==bStatus then
            return a.index<b.index
        else
            return aStatus<bStatus
        end
    end
    table.sort(dataList,sortFunc)
    return dataList
end

function acYcyDialogTab3:initTableView()
    local acVo = acYcyVoApi:getAcVo()

    local topH = acYcyVoApi:getTopH()

	local topPosY = acYcyVoApi:getContentPosY()+5

	local menuBtn = CCMenu:create()
    menuBtn:setPosition(0,0)
    menuBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(menuBtn)

	local tabStr = {getlocal("allianceDomain_war_reward_2"),getlocal("allianceDomain_war_reward_1")}
    local layerTb = {}
    local selectIdx = 1
    local acVo = acYcyVoApi:getAcVo()

    self.tabTb = {}
    self.tvList = {}
    self.dataList = {}

    local function tabItemRefresh(tag,flag)
        if self.tabTb[tag] then
            self.tabTb[tag]:setEnabled(flag)
            local label=tolua.cast(self.tabTb[tag]:getChildByTag(31),"CCLabelTTF")
            label:setScale(1/self.tabTb[tag]:getScale())
            label:setColor(flag==false and G_tabTitleColorSelected or G_tabTitleColorUnselected)
        end
        if layerTb[tag] then
            layerTb[tag]:setVisible(not flag)
            layerTb[tag]:setPosition(flag==false and ccp(0,0) or ccp(-9999,-9999))
        end
    end

    local function clickTabHandler(tag)
        PlayEffect(audioCfg.mouseClick)
        if selectIdx~=tag then
            tabItemRefresh(selectIdx,true)
            selectIdx = tag
            tabItemRefresh(selectIdx,false)
        end
    end

    for tabIdx=1,2 do

        local tabItem = GetButtonItem("aD_btn2.png","aD_btn2Down.png","aD_btn2Down.png",clickTabHandler,nil,tabStr[tabIdx],G_getLS(24,20),31,nil,nil,nil,true)
        tabItem:setAnchorPoint(ccp(tabIdx%2,1))
        tabItem:setPosition(G_VisibleSizeWidth/2+math.pow(-1,tabIdx)*1,G_SH - topH - 10)
        tabItem:setScale((G_VisibleSizeWidth/2-15)/tabItem:getContentSize().width)
        menuBtn:addChild(tabItem)
        tabItem:setTag(tabIdx)
        self.tabTb[tabIdx] = tabItem

        local noticeSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
        noticeSp:setAnchorPoint(ccp(0.5,0.5))
        noticeSp:setPosition(tabItem:getContentSize().width-4,tabItem:getContentSize().height-4)
        noticeSp:setTag(1085)
        noticeSp:setVisible(false)
        noticeSp:setScale(1/tabItem:getScale())
        tabItem:addChild(noticeSp,10)

        local label=tolua.cast(tabItem:getChildByTag(31),"CCLabelTTF")
        label:setScale(1/tabItem:getScale())

        local layer = CCLayer:create()
        layer:setContentSize(CCSize(G_VisibleSizeWidth,tabItem:getPositionY()-tabItem:getContentSize().height*tabItem:getScale()-5))
        self.bgLayer:addChild(layer)
        if tabIdx==selectIdx then
            tabItem:setEnabled(false)
            layer:setPosition(0,0)
        else
            layer:setPosition(-9999,-9999)
            layer:setVisible(false)
        end
        layerTb[tabIdx] = layer

        local listTv
        local cellWidth = layer:getContentSize().width 
        local cellHeight = 140
        self.dataList[tabIdx] = self:getRewardData(tabIdx)
        local cellNum = SizeOfTable(self.dataList[tabIdx])
        
        -- 显示部队列表
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("newCellBg_gray.png",CCRect(10, 10, 1, 1),function ()end)
                backSprite:setContentSize(CCSizeMake(582, 135))
                backSprite:setAnchorPoint(ccp(0.5,0.5))
                backSprite:setPosition(cellWidth/2,cellHeight/2)
                cell:addChild(backSprite)
                G_addSp(backSprite, ccp(0,G_getH(backSprite)-2), "newTextBg_gray.png", {anchorCcp=ccp(0,1),childNum=0})

                local bgWidth = backSprite:getContentSize().width
                local bgHeight = backSprite:getContentSize().height

                local cellIdx = idx+1
                local cellData = self.dataList[tabIdx][cellIdx]

                local function checkTvScroll()
                    if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        return true
                    else
                        return false
                    end
                end

                local scheduleNum = tabIdx==1 and acYcyVoApi:getMyCostColor() or acYcyVoApi:getAllianceLightPic()
                local rewardNameStr = getlocal("acYcy_rewardName_"..tabIdx,{scheduleNum,cellData.value})
                if acVo and acVo.version and acVo.version > 1 then
                    rewardNameStr = getlocal("acYcy_rewardName_"..tabIdx.."_v"..acVo.version,{scheduleNum,cellData.value})
                end
			    local scheduleLb = GetTTFLabelWrap(rewardNameStr,G_getLS(20,16),CCSizeMake(bgWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                scheduleLb:setAnchorPoint(ccp(0,0.5))
                scheduleLb:setPosition(10,bgHeight-17)
                backSprite:addChild(scheduleLb)

                local reward = FormatItem(cellData.r, nil, true)
			    local rewardNum = #reward
			    local posXTb = G_getIconSequencePosx(1,95,25,rewardNum)
			    for k,v in pairs(reward) do
					local iconSp = G_getItemIcon(v,80,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,true)
					iconSp:setAnchorPoint(ccp(0,0.5))
					iconSp:setPosition(posXTb[k],(bgHeight-40)/2)
					iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
					backSprite:addChild(iconSp)
                    if v.type=="p" then
                        G_showPropDetail2(v.key,iconSp,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
                    end
				end

                local rewardStatus = acYcyVoApi:getRewardStatus(tabIdx,cellData.index)
			    if rewardStatus==4 then
			    	local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5, 5, 1, 1),function()end)
	                blackBg:setContentSize(backSprite:getContentSize())
	                blackBg:setAnchorPoint(ccp(0.5,0.5))
	                blackBg:setPosition(getCenterPoint(backSprite))
                    blackBg:setOpacity(180)
	                backSprite:addChild(blackBg,2)

                    local unlockNum = tabIdx==1 and acYcyVoApi:getAllianceLightPic() or acYcyVoApi:getMyCostColor()
                    local unlockStr = getlocal("elite_unlock_condition")..getlocal("acYcy_rewardName_"..(3-tabIdx),{unlockNum,cellData.unlockParam})
                    if acVo and acVo.version and acVo.version > 1 then
                        unlockStr = getlocal("elite_unlock_condition")..getlocal("acYcy_rewardName_"..(3-tabIdx).."_v"..acVo.version,{unlockNum,cellData.unlockParam})
                    end
	                local unlockLb = GetTTFLabelWrap(unlockStr,22,CCSizeMake(blackBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
				    unlockLb:setAnchorPoint(ccp(0.5,0.5))
				    unlockLb:setPosition(getCenterPoint(blackBg))
                    unlockLb:setColor(G_PropertyColor23)
				    blackBg:addChild(unlockLb)
                else
                    local function operateHandler()
                        if self and listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                            PlayEffect(audioCfg.mouseClick)
                            if rewardStatus==0 then
                                local function requestCallBack(fn,data)
                                    local ret,sData=base:checkServerData(data)
                                    if ret==true then
                                        acYcyVoApi:updateData(sData.data.ycy)
                                        FormatItem2(sData.data.ycy.reward,true,true)
                                        self:refreshTv(tabIdx)
                                    end
                                end
                                socketHelper:ycy_reward(requestCallBack,tabIdx,cellData.index)
                            elseif rewardStatus==1 then
                                self.parent:tabClick(0)
                            end
                        end
                    end
                    
                    local btnPic1,btnPic2 = "newUI_btn1.png","newUI_btn1.png"
                    if rewardStatus==0 then
                        btnPic1,btnPic2 = "newUI_btn2.png","newUI_btn2.png"
                    end
                    local btnItem=GetButtonItem(btnPic1,btnPic2,btnPic2,operateHandler,13,getlocal("acYcy_taskBtn_"..rewardStatus),G_getLS(22,18))
                    btnItem:setAnchorPoint(ccp(1,0.5))
                    btnItem:setPosition(bgWidth-20,(bgHeight-40)/2-(tabIdx-1)*10)
                    if rewardStatus>1 then
                        btnItem:setEnabled(false)
                    end

                    local btnMenu=CCMenu:createWithItem(btnItem)
                    btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                    btnMenu:setPosition(ccp(0,0))
                    backSprite:addChild(btnMenu)

                    if tabIdx==2 then -- 军团奖励需要显示领取数量
                        local config = acYcyVoApi:getCfg()
                        local allianceRewardTimes = acYcyVoApi:getAllianceRewardTimes(cellData.index)
                        local leftNumLb = GetTTFLabelWrap((config.reward2Limit-allianceRewardTimes).."/"..config.reward2Limit,22,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                        leftNumLb:setAnchorPoint(ccp(0.5,0))
                        leftNumLb:setPosition(btnItem:getPositionX()-btnItem:getContentSize().width/2,btnItem:getPositionY()+btnItem:getContentSize().height/2+2)
                        backSprite:addChild(leftNumLb)
                        if (config.reward2Limit-allianceRewardTimes)<=0 then
                            leftNumLb:setColor(G_ColorRedFlower)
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
        listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,layer:getContentSize().height-20),nil)
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        listTv:setAnchorPoint(ccp(0,0))
        listTv:setPosition(ccp(0,20))
        listTv:setMaxDisToBottomOrTop(80)
        layer:addChild(listTv)
        self.tvList[tabIdx] = listTv
    end
end

function acYcyDialogTab3:refreshTv(target)
    local function refreshHandler(idx)
        self.dataList[idx] = self:getRewardData(idx)
        local listTv = self.tvList[idx]
        local recordPoint = listTv:getRecordPoint()
        listTv:reloadData()
        listTv:recoverToRecordPoint(recordPoint)
    end
    if target then
        refreshHandler(target)
    else
        for tabIdx=1,2 do
            refreshHandler(tabIdx)
        end
    end
end

function acYcyDialogTab3:tick()
    local function setRedPointVisible(idx,flag)
        local tabItem = tolua.cast(self.tabTb[idx],"CCNode")
        local pointSp = tolua.cast(tabItem:getChildByTag(1085),"CCSprite")
        pointSp:setVisible(flag)
    end
    local rewardNum1 = acYcyVoApi:getCanReward(1)
    local rewardNum2 = acYcyVoApi:getCanReward(2)
    -- 是否有奖励可以领取
    if rewardNum1>0 then
        setRedPointVisible(1,true)
    else
        setRedPointVisible(1,false)
    end
    -- 是否有奖励可以领取
    if rewardNum2>0 then
        setRedPointVisible(2,true)
    else
        setRedPointVisible(2,false)
    end
end

function acYcyDialogTab3:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil
end
