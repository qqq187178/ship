-- 极品融合器 选择模块 
bestMixerDialogTab1={}

function bestMixerDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tv = nil
	nc.functionTb = {}
	nc.tvNum = 0

	return nc
end

function bestMixerDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTableView()

	return self.bgLayer
end

function bestMixerDialogTab1:initTableView()

    -- 跳转方法
    local function goToHandler(tag)
        if tag==55 then
            allShopVoApi:showAllPropDialog(self.layerNum+1,"bestMixer")
        else
            local function requestCallBack()
                bestMixerVoApi:showPutInDialog(self.layerNum+1,tag)
            end
            bestMixerVoApi:initOtherData(requestCallBack,tag)
        end
    end

    -- 超级装备
    local seTb={icon="superequipShopIcon.png",iconbg="blueBg.png",nameKey="superEquip_title",callBack=goToHandler,index=1,height=70}
    table.insert(self.functionTb,seTb)

    -- 海兵方阵
    local armorTb={icon="armorMatrixShopIcon.png",iconbg="blueBg.png",nameKey="armorMatrix",callBack=goToHandler,index=2,height=90}
    table.insert(self.functionTb,armorTb)

    -- 配件
    local acTb={icon="accessoryShopIcon.png",iconbg="blueBg.png",nameKey="accessory",callBack=goToHandler,index=3,height=75}
    table.insert(self.functionTb,acTb)

    -- 异星武器
    local awTb={icon="alienWeapon_aw8.png",iconbg="blueBg.png",nameKey="alienWeapon",callBack=goToHandler,index=4,height=90}
    table.insert(self.functionTb,awTb)

    -- 指挥官徽章
    local awTb={icon="medal_systemIcon.png",iconbg="blueBg.png",nameKey="medal_system",callBack=goToHandler,index=5,height=90}
    table.insert(self.functionTb,awTb)

    -- 代币商店
    local shopTb={icon="bestMixerShopIcon.png",iconbg="blueBg.png",nameKey="bestMixer_shop_title",callBack=goToHandler,index=55,height=100}
    table.insert(self.functionTb,shopTb)

    -- 按钮排序
    local function sortAsc(a, b)
        if a and b and a.index and b.index and tonumber(a.index) and tonumber(b.index) then
            return a.index < b.index
        end
    end
    table.sort(self.functionTb,sortAsc)

	self.tvNum = SizeOfTable(self.functionTb)
    self.tvBgWidth = G_VisibleSizeWidth-40

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_topBg.png",CCRect(45, 30, 10, 10),function ( ) end)
    topBg:setContentSize(CCSizeMake(self.tvBgWidth,100))
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-175)
    topBg:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(topBg)

    local topDescLb=GetTTFLabelWrap(getlocal("bestMixer_main_topDesc"),G_t5,CCSizeMake(self.tvBgWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    topDescLb:setAnchorPoint(ccp(0,0.5))
    topDescLb:setPosition(25,topBg:getContentSize().height/2)
    topBg:addChild(topDescLb)

    local function showInfoHandler(hd, fn, idx)
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("bestMixer_main_topInfo6"),getlocal("bestMixer_main_topInfo5"),getlocal("bestMixer_main_topInfo4"),getlocal("bestMixer_main_topInfo3",{bestMixerCfg.main.composeTime,bestMixerCfg.main.mergeRate}),getlocal("bestMixer_main_topInfo2"),getlocal("bestMixer_main_topInfo1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local tipItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfoHandler)
    tipItem:setAnchorPoint(ccp(1,0.5))
    tipItem:setPosition(topBg:getContentSize().width-27,topDescLb:getPositionY())
    local tipMenu = CCMenu:createWithItem(tipItem)
    tipMenu:setPosition(0,0)
    tipMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topBg:addChild(tipMenu, 5)

	if self.tv==nil then
		local function tvCallBack(...)
		   	return self:eventHandler(...)
		end
		local hd=LuaEventHandler:createHandler(tvCallBack)
		self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,G_VisibleSizeHeight-200-topBg:getContentSize().height-15),nil)
		self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
		self.tv:setPosition(ccp(20,35))
		self.bgLayer:addChild(self.tv)
		self.tv:setMaxDisToBottomOrTop(80)
	else
		self.tv:reloadData()
	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function bestMixerDialogTab1:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum
	elseif fn=="tableCellSizeForIndex" then
		return  CCSizeMake(self.tvBgWidth,150)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

        local function cellClick(hd,fn,idx)
        end
        local hei = 150-10
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),cellClick)
        backSprie:setContentSize(CCSizeMake(self.tvBgWidth-10, hei))
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setPosition(ccp(5,5))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)

        local mIcon=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
        mIcon:setAnchorPoint(ccp(0.5,0.5))
        mIcon:setPosition(ccp(70,backSprie:getContentSize().height/2))
        if self.functionTb[idx+1].height then
            mIcon:setScale(self.functionTb[idx+1].height/mIcon:getContentSize().height)
        end
        backSprie:addChild(mIcon,2)

        if self.functionTb[idx+1].iconbg then
            local iconBg = CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].iconbg)
            iconBg:setAnchorPoint(ccp(0.5,0.5))
            iconBg:setPosition(ccp(mIcon:getPositionX(),mIcon:getPositionY()))
            backSprie:addChild(iconBg,1)
        end

        local nameFontSize = 28
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            nameFontSize = 25
        end
        local nameLb=GetTTFLabelWrap(getlocal(self.functionTb[idx+1].nameKey),G_t4,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0,1))
        nameLb:setPosition(ccp(70+70,backSprie:getContentSize().height-30-30))
        backSprie:addChild(nameLb)

        local function onSelectAll(tag)
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.functionTb[idx+1].callBack(tag)
            end
        end
        local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onSelectAll,nil,getlocal("allianceWar_enter"),25)
        selectAllItem:setAnchorPoint(ccp(1,0.5))
        selectAllItem:setEnabled(true)
        local selectAllBtn=CCMenu:createWithItem(selectAllItem)
        selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-20,backSprie:getContentSize().height/2))
        backSprie:addChild(selectAllBtn)
        selectAllItem:setTag(self.functionTb[idx+1].index)
		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

function bestMixerDialogTab1:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.tv = nil
	self.functionTb = nil
	self.tvNum = nil

	self = nil
end
