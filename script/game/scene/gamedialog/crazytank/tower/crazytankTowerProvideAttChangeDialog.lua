--[[
	塔-养成 属性切换
]]

local crazytankTowerProvideAttChangeDialog = class("crazytankTowerProvideAttChangeDialog", smallDialog:new())

function crazytankTowerProvideAttChangeDialog:dispose()
    eventDispatcher:removeEventListener("crazytank.tower.provide.change.close", self.closeListener)
    self.closeListener = nil
    
    eventDispatcher:removeEventListener("crazytank.tower.provideattchange.refresh", self.propListener)
    self.propListener = nil    

    crazytankVoApi:removeShowedDialog(self)
	self = nil
end


function crazytankTowerProvideAttChangeDialog:ctor(layerNum)
	self.layerNum = layerNum
    crazytankVoApi:addShowedDialog(self)

    self.isTouch= true
    local size = CCSizeMake(546, 400)

    local dialogBg, closeBtn, closeMenu = G_CreateCrazytank_SmallDialog2(size, handler(self, self.close), self.layerNum ,{addBlackBg = true})

    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    --标题
    local titleSp = G_addSp3(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5 , G_getH(self.bgLayer) - 40 ), "crazytank_titlebg.png",{  anchorCcp = ccp(0.5, 0.5)})
    G_addLb(titleSp, ccp( G_getW(titleSp) * 0.5, G_getH(titleSp) * 0.5), getlocal("allianceSkin_btnLb2") , G_getLS(25,22),  {bold = true, anchorCcp = ccp(0.5, 0.5)})

    self.payTb = crazytankVoApi:getTowerProvideChangePay()

    local openShopFunc = function()
    	crazytankVoApi:openTowerShopDialog(self.layerNum + 1)
    end
	--道具
	local propBg = G_addScale9Sp2(self.bgLayer, ccp(35, G_getPy(titleSp) - G_getH(titleSp) - 5 ), "crazytank_tower_propbg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(100, 30), { callFun =openShopFunc , touchNum = 10, layerNum = self.layerNum, anchorCcp = ccp(0, 0.5)})
	G_addSp3(propBg, ccp(0, G_getH(propBg) * 0.5 + 1), "crazytank_" .. self.payTb.propId .. ".png", { scale = 0.45, anchorCcp = ccp(0.5, 0.5)})
	--加号
	G_addSp3(propBg, ccp(G_getW(propBg) - 2, G_getH(propBg) * 0.5 ), "crazytank_addbtn.png", { scale = 0.8,  anchorCcp = ccp(1, 0.5)})

	local haveNum = crazytankVoApi:getPropNum(self.payTb.propId)

	self.propLb = G_addLb(propBg, ccp( G_getW(propBg) * 0.5, G_getH(propBg) * 0.5), tostring(haveNum) , G_getLS(22,18),  {bold = true, anchorCcp = ccp(0.5, 0.5)})
	    

	local list = crazytankVoApi:getTowerProvideFight()
	local btnPy = G_getH(self.bgLayer) - 110
	--几个选项
	for index = 1, #list do
		local info = list[index]
		local btnBg = G_addScale9Sp2(self.bgLayer, ccp(0, 0) , "comBlackMask.png", CCRect(4, 4, 1, 1),
    		 			CCSizeMake(260, 60), { opacity = 100, anchorCcp = ccp(0.5, 1) })
    	
    	btnBg:setPositionY(btnPy)
    	if index % 2 == 1 then
    		btnBg:setPositionX(G_getW(self.bgLayer) * 0.25 + 5 )
    	else
    		btnBg:setPositionX(G_getW(self.bgLayer) * 0.75 - 5 )
    		btnPy = btnPy - G_getH(btnBg) - 10
    	end


	    if info.use then --生效中
		    local flagSp = G_addSp3(btnBg, ccp( G_getW(btnBg) - 60 ,G_getH(btnBg) * 0.5 ), "crazytank_provide_use_bg.png",{  anchorCcp = ccp(0.5, 0.5)})
		    G_addLb(flagSp, ccp( G_getW(flagSp) * 0.5, G_getH(flagSp) * 0.5), getlocal("into_effect") , G_getLS(22,18),  {bold = true, anchorCcp = ccp(0.5, 0.5)})
	    
		else --按钮
		    local function onClick()
		    	if info.isFree then --免费

		    	else
			    	local haveNum = crazytankVoApi:getPropNum(self.payTb.propId)
			    	if haveNum < self.payTb.num then --道具不足
		                local tipStr = getlocal("activity_generalRecall_lackPay")
		                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)
		                return 
			    	end
		    	end

	            crazytankVoApi:sockRequest("tower.choosefight", { id = info.index}, function(data)
	                local tipStr = getlocal("crazytank_provide_change_suc")
	                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)
	                
	                eventDispatcher:dispatchEvent("crazytank.tower.provide.refresh") --刷新页面
	              	eventDispatcher:dispatchEvent("crazytank.dialog.refresh",  {action = "tank.refresh"})
	                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
	                self:close()
	            end)
		    end
		    local btn = G_createBotton(btnBg, ccp( G_getW(btnBg) - 60 ,G_getH(btnBg) * 0.5 ), nil, "crazytank_provide_change_btn.png", "crazytank_provide_change_btn.png", "crazytank_provide_change_btn.png", onClick, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))     
		    G_addLb(btn, ccp( G_getW(btn) * 0.5, G_getH(btn) * 0.5 + 1), getlocal("allianceSkin_btnLb2") , G_getLS(23,20),  {bold = true, anchorCcp = ccp(0.5, 0.5)})
	    end

    	--描述
	   	local attStr = getlocal("crazytank_tower_spoils_name_" .. info.attrKey ) .. " +" .. crazytankVoApi:formatAttributeValue(info.attrKey, info.value)

		G_addWrapLb2(btnBg, ccp(10, G_getH(btnBg) * 0.5),attStr, G_getLS(20, 17), G_getW(btnBg) - 105, { fColor = ccc3(200,200,200),  anchorCcp = ccp(0, 0.5), bold = true})
    
	end

    local fid, freeFlag = crazytankVoApi:getTowerProvideCurrentFight()
	if freeFlag and freeFlag > 0 then --不免费

		if G_isZhCNorZhTW() then
		    --消耗 
		   	local changeStr = getlocal("crazytank_provide_change_tip")
			local useLb = G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5 - 25 , 50 ), changeStr, G_getLS(22, 17),  {bold = true, anchorCcp = ccp(0.5, 0.5)})
		   	local iconSp = G_addSp3(self.bgLayer, ccp(G_getPx(useLb) + G_getW(useLb) * 0.5,  G_getPy(useLb) ), "crazytank_" .. self.payTb.propId .. ".png", { scale = 0.45, anchorCcp = ccp(0, 0.5)})
			G_addLb(self.bgLayer, ccp( G_getPx(iconSp) + G_getW(iconSp, true) + 3, G_getPy(iconSp) ), "x" .. tostring(self.payTb.num), G_getLS(22, 19),  {bold = true, anchorCcp = ccp(0, 0.5)})
		else
		    --消耗 
		   	local changeStr = getlocal("crazytank_provide_change_tip")
			local useLb = G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5 , 65 ), changeStr, G_getLS(22, 17),  {bold = true, anchorCcp = ccp(0.5, 0.5)})
		   	local iconSp = G_addSp3(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5 - 20 ,  35 ), "crazytank_" .. self.payTb.propId .. ".png", { scale = 0.45, anchorCcp = ccp(0, 0.5)})
			G_addLb(self.bgLayer, ccp( G_getPx(iconSp) + G_getW(iconSp, true) + 3, G_getPy(iconSp) ), "x" .. tostring(self.payTb.num), G_getLS(22, 19),  {bold = true, anchorCcp = ccp(0, 0.5)})

		end


	else --免费
	   	local changeStr = getlocal("crazytank_provide_change_tip_free")
		G_addWrapLb2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, 50 ),changeStr, G_getLS(22, 19), G_getW(self.bgLayer) - 50 , { fColor = ccc3(200,200,200), lbType = "center", anchorCcp = ccp(0.5, 0.5), bold = true})
	end

	
    self.closeListener = function (event, data)
        self:close()
    end
    eventDispatcher:addEventListener("crazytank.tower.provide.change.close", self.closeListener) 

    self.propListener = function (event, data)
        self:refreshProp()
    end
    eventDispatcher:addEventListener("crazytank.tower.provideattchange.refresh", self.propListener) 

    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 197 then
        crazyTankGuideMgr:setGuideStepField(198,nil)
        crazyTankGuideMgr:toNextStep()
    end 
end

function crazytankTowerProvideAttChangeDialog:refreshProp()
    self.payTb = crazytankVoApi:getTowerProvideChangePay()
	local haveNum = crazytankVoApi:getPropNum(self.payTb.propId)
	if self.propLb then
		self.propLb:setString(tostring(haveNum))
	end
end


return crazytankTowerProvideAttChangeDialog
