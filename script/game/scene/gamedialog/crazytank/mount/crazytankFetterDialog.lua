--[[
 	羁绊
]]

local crazytankFetterDialog = class("crazytankFetterDialog", smallDialog:new())

function crazytankFetterDialog:dispose()
	crazytankVoApi:removeShowedDialog(self)
    eventDispatcher:removeEventListener("crazy.fetter.refresh", self.refreshListener)
    self.refreshListener = nil
end

function crazytankFetterDialog:ctor(layerNum)
    crazytankVoApi:addShowedDialog(self)

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 


    local size = CCSizeMake(546, 780 )
    local titleStr = getlocal("crazytank_fetter_title")

    local dialogBg, titleLb, closeBtn, closeMenu = G_CreateCrazytank_SmallDialog1(size, {titleStr }, handler(self, self.close), self.layerNum,{addBlackBg = true} )
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(size.width,size.height)
    self:show()

    --提示
    local strTb, formatTb = {}, {}
    for k = 1, 3 do
        local str = getlocal("crazytank_fetter_i" .. k)

        table.insert(strTb, str)
        local format = {}
        table.insert(formatTb, format)
    end

    --提示
    local function showRuleInfo( )
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"

        tipShowSmallDialog:showStrInfo(self.layerNum + 3, true, true, nil, getlocal("dialog_title_prompt"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

    end

    local iPx =  G_getPx(titleLb) + G_getW(titleLb) + 50
    G_createBotton(titleLb:getParent(),ccp( iPx ,  G_getPy(titleLb) ),nil,"menuinfoicon.png","menuinfoicon.png","menuinfoicon.png",showRuleInfo, 
        1, -(self.layerNum - 1) * 20 - 5, 2, nil, ccp(0, 0.5))


    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)

    self.list = crazytankVoApi:getFetterData()

	local cellSize = CCSizeMake(size.width, 180 )
	local tvSize = CCSizeMake(size.width, size.height - 100 - 60 )
	self.tv = G_createTableView(tvSize, SizeOfTable(self.list), cellSize, handler(self, self.tableCellAtIndex))
	self.tv:setAnchorPoint(ccp(0, 0))
	self.tv:setPosition(0, 63)
	self.tv:setMaxDisToBottomOrTop(0)
	self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
	self.bgLayer:addChild(self.tv, 1)     


	G_addWrapLb2(self.bgLayer, ccp(size.width/2, size.height - 74 ), getlocal("crazytank_fetter_des"), G_getLS(20,20), size.width - 30, 
					{ fColor = ccc3(200,200,200), zorder = 10, anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter })

	local recruitBg = G_addSp3(self.bgLayer, ccp(size.width/2 , 25 ), "crazy_mount_fetter_recruitbg.png", {anchorCcp = ccp(0.5, 0)})

	--获取将领
	local getLb = G_addLb(recruitBg, ccp(G_getW(recruitBg)/2 + 10, G_getH(recruitBg) / 2 ), getlocal("crazytank_mount_get"),
							G_getLS(19, 19), { fColor = G_ColorYellow,  anchorCcp = ccp(0.5, 0.5)})

	local icon = G_addSp3(recruitBg, ccp( G_getPx(getLb) - G_getW(getLb)/2 - 5, G_getPy(getLb)), "crazytank_mount_get_icon.png", { anchorCcp = ccp(1, 0.5)})
	local onClickGet = function()
        crazytankVoApi:openGetMountDialog(self.layerNum + 1)
	end

	G_addScale9Sp2(recruitBg, ccp(G_getPx(getLb), G_getPy(getLb)), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(G_getW(getLb) * 2, G_getH(getLb) * 2), { opacity = 0, touchNum = 10, layerNum = self.layerNum,  anchorCcp = ccp(0.5, 0.5), callFun = onClickGet,clickWait=true, })	
	
	do --获取将领加个动画
		local iconAniSp = G_addSp3(icon, getCenterPoint(icon), "crazytank_mount_get_ani1.png", { anchorCcp = ccp(0.5, 0.5)})
		local spcArr = CCArray:create()
        for kk = 1, 10 do
            local nameStr = "crazytank_mount_get_ani"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            spcArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(spcArr)
        animation:setDelayPerUnit(0.1)
        iconAniSp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
	end


    self.refreshListener = function (event, data)
    	if self.tv then
    		self.list = crazytankVoApi:getFetterData()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
    	end
    end
    eventDispatcher:addEventListener("crazy.fetter.refresh", self.refreshListener)	
end

function crazytankFetterDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
    local cellBg = G_addSp_noPlist(cell, "public/crazytank/crazy_mount_fetter_cellbg.jpg", ccp(cSize.width/ 2, cSize.height/2), {anchorCcp = ccp(0.5, 0.5)})
    
	local px  = 25
    local desStr = getlocal("crazytank_fetter_name" .. (idx + 1) )
	G_addWrapLb2(cellBg, ccp(px, G_getH(cellBg) - 18 ), desStr, G_getLS(20,18), G_getW(cellBg) - 60, 
				{ fColor = ccc3(200,200,200), anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter })
	local lineSp = G_addSp3(cellBg, ccp( G_getW(cellBg) / 2 + 60 , 15 ), "crazy_mount_fetter_line.png", { scaleX = 2, anchorCcp = ccp(0.5, 0)})

	local info = self.list[idx + 1]

	local py = G_getH(cellBg) / 2 - 10
	for index, qua in ipairs(info.condition) do
		local heroInfo = info.hero[index] or {}
		local mountId = heroInfo.mountId or - 1

		local callFun = function()
			local heroList = crazytankVoApi:getCanSelectMount(qua, heroInfo.slotId)
			if next(heroList) then
			    local crazytankFetterHouseDialog = require "luascript/script/game/scene/gamedialog/crazytank/mount/crazytankFetterHouseDialog"
			    crazytankFetterHouseDialog:create(self.layerNum + 1, heroList, info.key, index, mountId)
			else
	            local tipStr = getlocal("crazytank_fetter_no_list")
	            --飘字
	            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)
			end
		end

		local iconBg = G_addSp3(cellBg, ccp( px , py ), "crazytank_eq" .. qua .. ".png", { anchorCcp = ccp(0, 0.5), layerNum = self.layerNum, clickWait = true, callFun = callFun})
		px = px + G_getW(iconBg) + 20

		local nameStr = "?????"
		local nameColor = ccc3(200, 200, 200)
		if mountId > 0 then
			local pic = "crazytank_mount_icon" .. mountId .. ".png"
			nameStr = crazytankVoApi:getMountNameStr(mountId)
			G_addSp3(iconBg, getCenterPoint(iconBg), pic, { anchorCcp = ccp(0.5, 0.5)})
			nameColor = crazytankVoApi.ecolor[heroInfo.ra]

			G_addLb(iconBg, ccp(G_getW(iconBg) - 4, 4), "Lv." .. heroInfo.lv, G_getLS(20,17), {anchorCcp = ccp(1, 0)} )
		
		else
			G_addSp3(iconBg, getCenterPoint(iconBg), "crazy_mount_fetter_black_head.png", { anchorCcp = ccp(0.5, 0.5)})
			G_addSp3(iconBg, getCenterPoint(iconBg), "crazy_mount_fetter_add.png", { anchorCcp = ccp(0.5, 0.5)})
		end

		G_addWrapLb2(iconBg, ccp(G_getW(iconBg)/2 -0.5, -15 +0.5), nameStr, G_getLS(20,18), G_getW(iconBg) * 1.5, 
					{ fColor = ccc3(0,0,0), bold = true, anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter })
		G_addWrapLb2(iconBg, ccp(G_getW(iconBg)/2 +0.5, -15 - 0.5), nameStr, G_getLS(20,18), G_getW(iconBg) * 1.5, 
					{ fColor = ccc3(0,0,0), bold = true, anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter })		
		G_addWrapLb2(iconBg, ccp(G_getW(iconBg)/2, -15), nameStr, G_getLS(20,18), G_getW(iconBg) * 1.5, 
					{ fColor = nameColor,bold = true, anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter })

	end

	local fColor = ccc3(200, 200, 200)
	if info.active then
		fColor = G_ColorGreen
	end

	local attPx = G_getPx(lineSp) + 23
	local attPy = G_getH(cellBg) - 75
	local attributesKeySort = {"spd", "hp", "atk", "def", "bs", "ca", "da", "dg", "cr", "vt", "abs", "aca", "ada", "adg", "acr", "avt", "hpa", "ata", "igr"}
	for _, key in ipairs(attributesKeySort) do
		if info.sx[key] then
			local str1 = getlocal(string.format("crazytank_property_%s", key), {""})  
			local str2 = nil
			if key =="spd" then
				str2 = info.sx[key]
			else
				str2 = (info.sx[key] * 100) .. "%"
			end
			local attStr = str1 .. str2
			G_addWrapLb2(cellBg, ccp(attPx - 0.7 , attPy + 0.7), attStr , G_getLS(20,18), G_getW(cellBg) -  attPx, 
					{ fColor = ccc3(0,0,0), bold = true, anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter })

			G_addWrapLb2(cellBg, ccp(attPx + 0.7 , attPy - 0.7), attStr , G_getLS(20,18), G_getW(cellBg) -  attPx, 
					{ fColor = ccc3(0,0,0), bold = true, anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter })

			G_addWrapLb2(cellBg, ccp(attPx , attPy), attStr, G_getLS(20,18), G_getW(cellBg) -  attPx, 
					{ fColor = fColor, bold = true, anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter })

			attPy = attPy - 30
		end
	end


    local function showInfo( )
	    local crazytankFetterInfoDialog = require "luascript/script/game/scene/gamedialog/crazytank/mount/crazytankFetterInfoDialog"
	    crazytankFetterInfoDialog:create(self.layerNum + 1, info)
				
    end

    G_createBotton(cellBg,ccp( G_getW(cellBg) - 30 ,  G_getH(cellBg) - 18.5 ),nil,"crazy_mount_fetter_upbtn1.png","crazy_mount_fetter_upbtn2.png","crazy_mount_fetter_upbtn1.png",showInfo, 
        1, -(self.layerNum - 1) * 20 - 5, 2, nil, ccp(0.5, 0.5))

end

return crazytankFetterDialog