acJdgfMapSD=newSmallDialog:new()

function acJdgfMapSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 536
    nc.dialogHeight = 659
    self.rewardPreviewData = {}
    -- nc.addTableViewForbidSp = true -- 增加屏蔽层
    -- self.tvForbidCfg = { {nc.dialogHeight - 50, 15}, 8}
	return nc
end

function acJdgfMapSD:initOtherParams()
    self.mapIndex = self.dataTb.mapIndex or 1
end

function acJdgfMapSD:initContent()
    self.vo = acJdgfVoApi:getAcVo()
    local banner = G_addSp_noPlist(self.bgLayer, "public/acJdgf/ac_jdgf_map_banner.png", ccp(self.dialogWidth / 2,self.dialogHeight - 51), {anchorCcp=ccp(0.5,1)})
    local contentBg= G_addScale9Sp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight - 376),"newUI_bkg9.png",CCRect(14,14,1,1),CCSizeMake(520, 156),{anchorCcp=ccp(0.5, 1), childNum=1})

    self.curData = acJdgfVoApi:getMapDataByIndex(self.mapIndex)
    
    local itemW1 = 100
    local midW1 = 18
    
    -- 【修改】使用和 acJdgfMapDialog 一致的道具获取逻辑
    local propList = acJdgfVoApi:getPropList()
    local tb = {}
    for k, propData in pairs(propList) do
        -- 使用处理过的道具数据
        table.insert(tb, propData.rd)
    end
    
    local num = SizeOfTable(tb)
    local width = G_getW(contentBg)
    local posXTb = G_getIconSequencePosx(2,itemW1 + midW1,width / 2,num)
    
    -- 保存道具UI引用，用于购买后刷新
    self.propItems = {}
    
    for k,v in pairs(tb) do
        local icon,iconScale
        icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-4)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(ccp(posXTb[k],78))
        contentBg:addChild(icon)
        
        local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
        
        -- 【新增】添加+号按钮（未拥有道具且有剩余使用次数时显示）
        local addIcon = nil
        local maskSprite = nil
        if v.usageStatus == "not_owned" then
            -- 【新增】+号点击事件，弹出购买弹窗
            local function onAddClick()
                self:showPropPurchaseDialog(v.key)
            end
            maskSprite = G_addScale9Sp(icon, getCenterPoint(icon), "BlackBg.png", 
            CCRect(4, 4, 2, 2), CCSizeMake(icon:getContentSize().width, icon:getContentSize().height), 
            {layerNum = self.layerNum + 1, anchorCcp=ccp(0.5,0.5), childNum=1, opacity=180 ,ouchNum = 4,callFun = onAddClick})
            addIcon = G_addSp(icon, ccp(icon:getContentSize().width/2, icon:getContentSize().height/2), "ac_jdgf_prop_add.png", {anchorCcp=ccp(0.5,0.5)})
        end
        
        -- 保存UI元素引用
        self.propItems[k] = {
            icon = icon,
            numLb = numLb,
            addIcon = addIcon,
            propType = v.key,
            maskSprite = maskSprite,
            data = v
        }
        
        if v.type == "p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
        end
    end

    self.ctLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth / 2 - 12,105), getlocal("super_weapon_challenge_num").. acJdgfVoApi:getChangeTicketNum(),G_getLS(18,16), 300,{anchorCcp=ccp(0.5,0.5), lbType="center"})

    local tLb = GetTTFLabel(self.ctLb:getString(),G_getLS(18,16))


    local addClick = function()
        acJdgfVoApi:buyItem(self.layerNum,function()
            self:refreshUI()
        end)
    end
    local ct_add = G_addSp(self.bgLayer,ccp(G_getPx(self.ctLb)+G_getW(tLb)/2+15,105),"newUI_plusBtn.png",{scale=0.7,layerNum = self.layerNum,callFun = addClick,anchorCcp = ccp(0.5,0.5),tag = 2})


    local openFunc = function()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        if acJdgfVoApi:getChangeTicketNum() <= 0 then
            G_showTipsDialog(getlocal("backstage30055"))
            return
        end
        acJdgfVoApi:requestEnterLevel(self.mapIndex,function()
             acJdgfVoApi:showMapDialog(self.layerNum,{mapIndex = self.mapIndex})
             self:close()
        end)
    end
	local composeBtn, composeMenu = G_addBtn(self.bgLayer,self.layerNum,ccp(self.dialogWidth/2,34),getlocal("ac_yrj_lb_startChallenge"),"newUI_btn5.png","newUI_btn5.png", openFunc, {touchNum = 4,anchorCcp=ccp(0.5,0), childNum=1})
    self.composeBtn = composeBtn
end

function acJdgfMapSD:refreshUI()
    self.ctLb:setString(getlocal("super_weapon_challenge_num").. acJdgfVoApi:getChangeTicketNum())
    -- self.composeBtn:setEnabled(acJdgfVoApi:getChangeTicketNum() > 0)
end

-- 【新增】显示道具购买弹窗（与 acJdgfMapDialog 保持一致）
function acJdgfMapSD:showPropPurchaseDialog(propType)
    local propCfg = acJdgfVoApi:getAcCfg("propList")[propType]
    if not propCfg then
        return
    end
    
    local onePrice = propCfg.cost
    local canNum = math.floor(playerVoApi:getGems() / onePrice)
    canNum = canNum > 99 and 99 or canNum
    if canNum == 0 then 
        local function gotoPayHandler()
            G_goToDialog("gb", self.layerNum + 1, true)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500,400), 
            CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoPayHandler,
            getlocal("dialog_title_prompt"), getlocal("alliance_createAllianceNoGem"), 
            nil, self.layerNum+1, nil, nil, nil, getlocal("confirm"), getlocal("cancel"))
        return 
    end
    
    local function confirmFunc(selectNum)
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jdgf then
                acJdgfVoApi:updateData(sData.data.jdgf)
                FormatItem2(sData.data.reward, true, true)
                playerVoApi:setGems(playerVoApi:getGems() - selectNum * onePrice)
                -- 【新增】购买成功后刷新道具显示
                self:refreshPropDisplay()
            end
        end
        socketHelper:jdgf_buyitem(propType, selectNum, callback)
    end
    
    local params = {
        layerNum = self.layerNum + 1,
        titleStr = getlocal("activity_xpzp_tab2_new_price2"),
        width = 540,
        height = 500,
        jpgBg = true,
        dataTb = {
            selectCallBack = confirmFunc,
            item = FormatItem(propCfg.p)[1],
            btn = {pic = "newUI_btn5.png", str = getlocal("buy")},
            selectMax = canNum,
            selectMin = canNum > 0 and 1 or 0,
            costItem = FormatItem({u={{gem=onePrice,index=1}}})[1]
        },
    }
    params.dataTb.costItem.scale=0.4
    G_showSelectNumNewSD(params)
end

-- 【新增】刷新道具显示（购买后调用）
function acJdgfMapSD:refreshPropDisplay()
    if not self.propItems then
        return
    end
    
    -- 重新获取道具列表
    local propList = acJdgfVoApi:getPropList()
    
    -- 更新每个道具的显示
    for k, propData in pairs(propList) do
        local propItem = self.propItems[k]
        if propItem and propItem.numLb then
            -- 更新数量显示
            propItem.numLb:setString("x"..FormatNumber(propData.rd.num))
            
            -- 更新+号显示状态
            if propItem.addIcon then
                if propData.rd.usageStatus == "not_owned" then
                    propItem.addIcon:setVisible(true)
                    propItem.maskSprite:setVisible(true)
                else
                    propItem.addIcon:setVisible(false)
                    propItem.maskSprite:setVisible(false)
                    propItem.addIcon:setScale(0)
                    propItem.maskSprite:setScale(0)
                end
            end
            -- 更新数据引用
            propItem.data = propData.rd
        end
    end
end

function acJdgfMapSD:dispose()
    G_rj("public/acJdgf/ac_jdgf_map_banner.png")
    
    -- 【新增】清理道具UI引用
    self.propItems = nil
    
   if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
   end
end





