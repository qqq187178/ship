--[[
	询问是否招募
]]

local crazytankMountAskDialog = class("crazytankMountAskDialog", smallDialog:new())

function crazytankMountAskDialog:dispose()
    crazytankVoApi:removeShowedDialog(self)
	self = nil
end

function crazytankMountAskDialog:ctor(layerNum, info, callback)
    self.layerNum = layerNum
    crazytankVoApi:addShowedDialog(self)

    self.isTouch= true
    local size = CCSizeMake(400, 650)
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

    local normalChance = crazytankVoApi:getCfg().mountref1.chance
    local highChance = crazytankVoApi:getCfg().mountref2.chance

    --标题
    G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) - 50 ), getlocal("crazytank_mount_get_title"), 
        G_getLS(30,25),  {fColor = nil,anchorCcp = ccp(0.5, 0.5)})


    --背景框
	local bg = G_addScale9Sp2(self.bgLayer, ccp(size.width * 0.5, size.height - 90 ) , "crazytank_dialog_kuang.png", CCRect(60, 60, 2, 2),
     					CCSizeMake( size.width - 70, 400  ), { anchorCcp = ccp(0.5, 1)})

	--头像
	local scale = 1
	local pic = "crazytank_hq" .. info.ra .. ".png"
	local headBg = G_addSp3(bg, ccp(G_getW(bg) * 0.5, G_getH(bg) - 15), pic, {anchorCcp = ccp(0.5, 1)})
	headBg:setScale(scale)
	local headPic = "crazytank_mount_icon" .. info.id .. ".png"
	local headSp = G_addSp3(headBg,  getCenterPoint(headBg), headPic, {anchorCcp = ccp(0.5, 0.5)})
	--名字
	local nameStr = crazytankVoApi:getMountNameStr(info.id)
	local nameLb = G_addLb(headBg, ccp( G_getW(headBg) * 0.5, -10),nameStr , G_getLS(20, 18), { scale = 1/scale, anchorCcp = ccp(0.5, 1), fColor = nil})
    nameLb:setColor(crazytankVoApi.ecolor[info.ra])

    --属性 
    local attTb = crazytankVoApi:getMountAtt( info.id, 0, nil )
    local baseAtt = crazytankVoApi.attributesKeySort
    local lbPy = G_getH(bg) - 150
    for _, key in ipairs(baseAtt) do

    	local value = attTb[key]
        if value then
            local attStr = getlocal("crazytank_property_" .. key, {" "})
            G_addLb(bg, ccp( 50 , lbPy), attStr , G_getLS(22, 20), { zorder = 1, anchorCcp = ccp(0, 0.5)})
            local valueStr =  (value * 100 )  .. "%"
            G_addLb(bg, ccp( G_getW(bg) -50, lbPy), valueStr , G_getLS(20, 18), {zorder = 1, anchorCcp = ccp(1, 0.5)})

            G_addScale9Sp2(bg, ccp(G_getW(bg) * 0.5, lbPy), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_getW(bg) - 40, 40), { opacity = 50, anchorCcp = ccp(0.5, 0.5) }) 

            lbPy = lbPy - 50
        end
    end

    --招募
    local btnScale = 1
    local btn = G_createBotton(self.bgLayer, ccp( size.width * 0.5, 60 ), nil, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", function (...)
        local propNum = crazytankVoApi:getPropNum("p10")
        if propNum < info.pay then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("crazytank_name_p10")}))
            do return end
        end
    	if callback then
    		callback()
    	end
    	self:close()
    end, btnScale, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0))	

    G_addLb(btn, ccp(G_getW(btn) * 0.5, 15 ), getlocal("recruit"), G_getLS(20,20),  { fColor = ccc3(0,0,0),anchorCcp = ccp(0.5, 0.5)})

    local p10Sp = G_addSp3(btn, ccp( G_getW(btn) * 0.5, G_getH(btn) - 12 ), "crazytank_p10.png", {  anchorCcp = ccp(1, 0.5), scale = 0.35 * 1/btnScale, })
    --数量
    local costLb = G_addLb(btn, ccp( G_getPx(p10Sp) + 5 , G_getH(btn) - 12 ), info.pay, G_getLS(20,20),  {scale = 1/btnScale, bold = true, anchorCcp = ccp(0, 0.5)})

    local propNum = crazytankVoApi:getPropNum("p10")
    if propNum < info.pay then
        costLb:setColor(G_ColorRed)
    end
end

return crazytankMountAskDialog