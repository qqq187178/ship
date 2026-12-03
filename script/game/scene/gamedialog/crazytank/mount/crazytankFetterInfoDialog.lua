--[[
	属性信息
]]

local crazytankFetterInfoDialog = class("crazytankFetterInfoDialog", smallDialog:new())

function crazytankFetterInfoDialog:dispose()
	crazytankVoApi:removeShowedDialog(self)

end

function crazytankFetterInfoDialog:ctor(layerNum, data )
    crazytankVoApi:addShowedDialog(self)

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 
    self.data = data

    local size = CCSizeMake(400, 500 )

    local dialogBg = G_CreateCrazytank_SmallDialog2(size, handler(self, self.close), self.layerNum,{addBlackBg = true} )
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(size.width,size.height)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)



    local tvBg = G_addScale9Sp2(self.bgLayer, ccp(size.width * 0.5, 30), "crazytank_newUIBg1.png", CCRect(4, 4, 1, 1), CCSizeMake(size.width - 30, size.height - 70 ), 
                {opacity = 150, anchorCcp =ccp(0.5, 0)})

    local cellNum = SizeOfTable(self.data.showInfo)

	local cellHeight = G_getLS(125, 140)
	if not G_isIOS() and not G_isZhCNorZhTW() then
		cellHeight = G_getLS(125, 190)
	end
	local cellSize = CCSizeMake(G_getW(tvBg), cellHeight)
	local tvSize = CCSizeMake( G_getW(tvBg), G_getH(tvBg) - 20)
	self.tv = G_createTableView(tvSize, cellNum, cellSize, handler(self, self.tableCellAtIndex))
	self.tv:setAnchorPoint(ccp(0, 0))
	self.tv:setPosition(0, 10)
	self.tv:setMaxDisToBottomOrTop(0)
	self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
	tvBg:addChild(self.tv, 1)  

end


function crazytankFetterInfoDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
	local index = idx + 1

	local info = self.data.showInfo[index]
	local lvScale = 1.2
	local py = cSize.height - 25
    local lvBg = G_addSp3(cell, ccp(20, py ), "crazytank_newLvbg1.png", { scale = lvScale, anchorCcp = ccp(0, 0.5)})
    G_addLb(lvBg, ccp(5, G_getH(lvBg)/2), "Lv." .. index, G_getLS(20,20), { scale = 1/lvScale, anchorCcp = ccp(0, 0.5)} )
	

	local fColor1 = ccc3(200, 200, 200)
	local fColor2 = ccc3(200, 200, 200)
	if info.active and info.isUp then
		fColor1 = nil
		fColor2 = G_ColorGreen
	end

	local attributesKeySort = {"spd", "hp", "atk", "def", "bs", "ca", "da", "dg", "cr", "vt", "abs", "aca", "ada", "adg", "acr", "avt",  "hpa", "ata","igr"}
	local attPx = G_getPx(lvBg) + G_getW(lvBg) + 20
	local attPy = py
	for _, key in ipairs(attributesKeySort) do
		if info.buff[key] then
			local str1 = getlocal(string.format("crazytank_property_%s", key), {""})  
			local str2 = nil
			if key =="spd" then
				str2 = info.buff[key]
			else
				str2 = (info.buff[key] * 100) .. "%"
			end

			local lb1 = G_addLb(cell, ccp(attPx , attPy), str1, G_getLS(20,18), { fColor = fColor1, bold = true, anchorCcp = ccp(0, 0.5)} )
			G_addLb(cell, ccp(G_getPx(lb1) + G_getW(lb1) + 1 , attPy), str2, G_getLS(20,18), { fColor = fColor2, bold = true, anchorCcp = ccp(0, 0.5)} )
	

			attPy = attPy - 30
		end
	end

	if not info.isUp then
		attPy = attPy + 15
		G_addWrapLb2(cell, ccp(attPx , attPy), getlocal("crazytank_fetter_bufflv", {info.lv}), G_getLS(20,18), cSize.width -  attPx, 
				{ fColor = G_ColorRed, anchorCcp = ccp(0, 1), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop})
	end		

end

return crazytankFetterInfoDialog