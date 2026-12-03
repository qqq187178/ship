acOpenyearTab2 ={}
function acOpenyearTab2:new(layerNum)
        local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    return nc
end

function acOpenyearTab2:init()
	self.bgLayer=CCLayer:create()

	local banner = G_addSp_noPlist(self.bgLayer, "public/acKndj/ac_kndj_banner_s.png", ccp(0,G_SH - 255), {anchorCcp=ccp(0,0)})
    local flg = G_addSp(self.bgLayer,ccp(0,0),"ac_kndj_czd.png")

    local fs = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fs=22
    end
	local lbH=self.bgLayer:getContentSize().height-200
	local desLb=GetTTFLabelWrap(getlocal("activity_openyear_des2"),fs,CCSize(460,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    desLb:setAnchorPoint(ccp(0,0.5))
    desLb:setPosition(50,lbH)
    desLb:setColor(ccc3(255,235,156))
    self.bgLayer:addChild(desLb)
    lbH=lbH-50-30

    -- 今日充值

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_kndj_cz_sld.png",CCRect(2,2,2,2),function()end)
    local rect=CCSizeMake(G_SW,47)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setPosition(ccp(G_SW / 2,G_SH- 270))
    touchDialogBg:setOpacity(120)
    self.bgLayer:addChild(touchDialogBg)

    local rechargeLb=GetTTFLabel(getlocal("activity_openyear_recharge_des",{acOpenyearVoApi:getV()}),25)
    rechargeLb:setAnchorPoint(ccp(0.5,0.5))
    rechargeLb:setPosition(G_SW/ 2,G_VisibleSizeHeight-272)
    self.bgLayer:addChild(rechargeLb,2)
    self.rechargeLb=rechargeLb

    local iconGold=CCSprite:createWithSpriteFrameName("IconGold.png")
    iconGold:setPosition(rechargeLb:getContentSize().width,rechargeLb:getContentSize().height/2)
    iconGold:setAnchorPoint(ccp(0,0.5))
    rechargeLb:addChild(iconGold,2)
    self.iconGold=iconGold


    -- 充值按钮
    local function rewardTiantang()
		if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum+1)
		-- 跳转充值

	end
	local rechargeItem=GetButtonItem("ac_kndj_cz_btn.png","ac_kndj_cz_btn.png","ac_kndj_cz_btn.png",rewardTiantang,nil,getlocal("recharge"),25)
	local rechargeBtn=CCMenu:createWithItem(rechargeItem);
	rechargeBtn:setTouchPriority(-(self.layerNum-1)*20-4);
	rechargeBtn:setPosition(ccp(G_VisibleSizeWidth/2,60))
	self.bgLayer:addChild(rechargeBtn,2)


    self.tvH= G_SH - 225 - G_getH(flg)
    self:addTV()

	return self.bgLayer
end

function acOpenyearTab2:addTV()
	self.cellHeight=111
	self.needMoneyTb,self.rechargeReward=acOpenyearVoApi:getNeedMoneyAndReward()
	self.tvHeight=SizeOfTable(self.needMoneyTb)*self.cellHeight+40

    local tvSy=self.tvH
    if G_isIphone5()==true or G_isIphoneX() == true or G_isIPad(1,2) == 1 then
        tvSy = self.tvH-60
    end
	local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,tvSy),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,115))
    self.bgLayer:addChild(self.tv)
    -- self.tv:setMaxDisToBottomOrTop(120)

    --以下代码处理上下遮挡层
   local function forbidClick()
   
   end
   self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
   self.topforbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
   self.topforbidSp:setAnchorPoint(ccp(0,0))
   self.bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
   self.bottomforbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
   self.bottomforbidSp:setAnchorPoint(ccp(0,0))
   local topY
   local topHeight
   if(self.tv~=nil)then
     local tvX,tvY=self.tv:getPosition()
     topY=tvY+self.tv:getViewSize().height
     topHeight=G_SH-topY
   else
     topHeight=0
     topY=0
   end
   self.topforbidSp:setContentSize(CCSize(G_SW,topHeight))
   self.topforbidSp:setPosition(0,topY)
   self.bgLayer:addChild(self.topforbidSp)

   self.topforbidSp:setContentSize(CCSize(G_SW,115))
   self.bgLayer:addChild(self.bottomforbidSp)
   self.bottomforbidSp:setPosition(0,0)
   self.topforbidSp:setVisible(false)
   self.bottomforbidSp:setVisible(false)
end

function acOpenyearTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then	 	
        return SizeOfTable(self.rechargeReward)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize=CCSizeMake(G_SW,self.cellHeight + 5)
		return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellNode
        local bH = 111
        local cellData = self.rechargeReward[idx + 1]
        local index = SizeOfTable(self.rechargeReward) - idx
        if cellData then
            local barSprie = G_addSp(cell,ccp(G_SW / 2,56),"ac_kndj_cz_dyd.png",{childNum = 2,anchorCcp=ccp(0.5,0.5)})

            local line =G_addSp(barSprie, ccp(43,bH / 2), "ac_kndj_pro_s.png", {anchorCcp=ccp(0.5,0)})

            local nf =G_addSp(barSprie, ccp(53,bH / 2), "ac_kndj_dc.png", {anchorCcp=ccp(0.5,0.5)})
            line:setScaleY(0.75)
            local proNum = G_addLb(nf,ccp(38,G_getH(nf) / 2),self.needMoneyTb[idx + 1],G_getLS(18,16),{anchorCcp = ccp(0.5,0.5)})
            
            local ok_lb = G_addWrapLb(barSprie,ccp(G_SW - 75,bH / 2),"",G_getLS(20,16),200,{anchorCcp=ccp(1,0.5),lbType = "right"})

            local function goBtnCallback1(idx,y)
                self:goBtnBack(idx)
            end
            local goBtn,btnLable=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,index,getlocal("daily_scene_get"),22,7)
            goBtn:setAnchorPoint(ccp(1,0.5))
            goBtn:setSelectedImage(nil)
            local bigRewardMenu=CCMenu:createWithItem(goBtn)
            bigRewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            bigRewardMenu:setPosition(ccp(G_getW(barSprie) - 15,self.cellHeight / 2))
            barSprie:addChild(bigRewardMenu)
    
            local rd = FormatItem(cellData, nil, true)
            local itemW1 = 70
            local midW1 = 15
            local sx = 142
            local state=acOpenyearVoApi:getRechargeState(index)
            if #rd > 4 then
                sx = 125
                itemW1 = 62
                midW1 = 7
            end
            for k,v in pairs(rd) do
                local able = acOpenyearVoApi:isOptionalProp(v)
                if able then
                    local type = acOpenyearVoApi:getRechargeRecordType(index,state == 3)
                    if type ~= 0 then
                        local num = v.num
                        v = acOpenyearVoApi:getFdProp(type)
                        v.num = num
                    end
                end
                local cFunc = function(hd,fn,idx)
                    local state=acOpenyearVoApi:getRechargeState(index)
                    if able and state~=3 then   --可选福袋
                        local params = {
                            title = v.name,
                            idx  = index,
                            num = v.num,
                            okFunc = function()
                                local recordPoint=self.tv:getRecordPoint()
                                self.tv:reloadData()
                                self.tv:recoverToRecordPoint(recordPoint)
                            end
                        }
                        self:showChooseSD(params)
                        return false
                    else
                        return true
                    end
                end
                local icon,iconScale
                icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,cFunc)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),bH / 2))
                barSprie:addChild(icon)
                local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)
                local sp_change = G_addSp(icon,ccp(icon:getContentSize().width,icon:getContentSize().height),"ac_kndj_change.png",{scale = 1 / iconScale,anchorCcp = ccp(1,1)})
                sp_change:setVisible(able and state~=3)
                if v.type == "p" then
                    G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
                end
            end
            cellNode = {goBtn = goBtn,proNum = proNum,btnLable = btnLable,ok_lb = ok_lb,line =line,nf = nf}
        end
        self:updateCell(cellNode,index)
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end

function acOpenyearTab2:updateCell(cell,idx,cfg)
    local state=acOpenyearVoApi:getRechargeState(idx)
    G_changeSprite(cell.line,"ac_kndj_pro_s1.png")
    G_changeSprite(cell.nf,"ac_kndj_wdc.png")

    if state == 1 then   -- 未完成
        cell.goBtn:setVisible(false)
        cell.ok_lb:setVisible(true)
        cell.ok_lb:setString(getlocal("noReached"))
        G_changeBtnNormalImage(cell.goBtn,"newUI_btn5.png")
    elseif state == 2 then 
        cell.goBtn:setVisible(true)
        cell.ok_lb:setVisible(false)
        G_changeSprite(cell.nf,"ac_kndj_dc.png")
        local able = acOpenyearVoApi:getRechargeState(idx + 1)
        if able == 2  or able == 3 then
            G_changeSprite(cell.line,"ac_kndj_pro_s.png")
        end
        G_changeBtnNormalImage(cell.goBtn,"newUI_btn6.png")
    elseif state == 3 then 
        cell.goBtn:setVisible(false)
        cell.ok_lb:setVisible(true)
        cell.ok_lb:setString(getlocal("activity_hadReward"))
        G_changeSprite(cell.nf,"ac_kndj_dc.png")
        local able = acOpenyearVoApi:getRechargeState(idx + 1)
        if able == 2  or able == 3 then
            G_changeSprite(cell.line,"ac_kndj_pro_s.png")
        end
        G_changeBtnNormalImage(cell.goBtn,"newUI_btn5.png")
    end

    if idx == SizeOfTable(self.rechargeReward) then
        cell.line:setVisible(false)
    end
end 

function acOpenyearTab2:goBtnBack(idx)
    local state=acOpenyearVoApi:getRechargeState(idx)
    local recordType = acOpenyearVoApi:getRechargeRecordType(idx)
    if state == 1 then  
        
    elseif state == 2 then 
        if recordType == 0 then
            G_showTipsDialog(getlocal("ac_openyear2024_choose_RewardTips"))
            return 
        end
        local function refreshFunc(rewardlist)
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            local num = acOpenyearVoApi:getRechargePropNum(idx)
            if recordType and recordType ~= 0 then   --插入选择的福袋奖励
                local item = acOpenyearVoApi:getFdProp(recordType)
                item.num = num
                table.insert(rewardlist,item)
            end 
            -- 此处加弹板
            if rewardlist then
                local data = {
                    dataTb = rewardlist,
                    layerNum = self.layerNum
                }
                acOpenyearVoApi:showOyRewardDialog(data)
            end
        end
        local action="rechargereward"
        local tid=idx
        local cid = recordType
        acOpenyearVoApi:socketOpenyear(action,refreshFunc,tid,nil,cid)
    end
end

function acOpenyearTab2:refresh()
    if self.tv then
        self.rechargeLb:setString(getlocal("activity_openyear_recharge_des",{acOpenyearVoApi:getV()}))
        self.iconGold:setPositionX(self.rechargeLb:getContentSize().width)
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    
end

function acOpenyearTab2:tick()
end

function acOpenyearTab2:showChooseSD(params)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearChooseRewardSD"
    local td = acOpenyearChooseRewardSD:new()
    local initData = {
        width = 571,
        height = 361,
        conW = 571,
        conH = 361,
        layerNum = self.layerNum + 5,
        titleStr = params.title or "",
        noTouch = true,
        dataTb = {
            idx = params.idx or 0,
            num = params.num or 0,
            okCallBack = params.okFunc
        },
    }
    td:init(initData)
end

function acOpenyearTab2:dispose( )
    G_rj("public/acKndj/ac_kndj_banner_s.jpg")
    acOpenyearVoApi:saveLocalRecordRecharge()
    self.layerNum=nil
    self.tv=nil
    self.iconGold=nil
    self.rechargeLb=nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end