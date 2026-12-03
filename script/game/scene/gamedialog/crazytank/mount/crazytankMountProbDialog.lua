--[[
	获取概率
]]

local crazytankMountProbDialog = class("crazytankMountProbDialog", smallDialog:new())


function crazytankMountProbDialog:dispose()
    crazytankVoApi:removeShowedDialog(self)
	self = nil
end


function crazytankMountProbDialog:ctor(layerNum)
	self.layerNum = layerNum
    crazytankVoApi:addShowedDialog(self)

    self.isTouch= true
    local size = CCSizeMake(500, 650)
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
    G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) - 50 ), getlocal("crazytank_mount_prop_title"), 
        G_getLS(30,25),  {fColor = nil,anchorCcp = ccp(0.5, 0.5)})

    --普通刷新 
    local normalBg = G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5 , G_getH(self.bgLayer) - 100  ), "crazytank_dialog_kuang.png", CCRect(60, 60, 2, 2),
                            CCSizeMake(G_getW(self.bgLayer) - 40, 200), { anchorCcp = ccp(0.5, 1)})  

    local normalLb = G_addLb(normalBg, ccp(40, G_getH(normalBg) - 20 ), getlocal("crazytank_mount_get_rn"), 
                                G_getLS(22,22),  {fColor = nil,anchorCcp = ccp(0, 1)})

    local px = 40
    local py = G_getPy(normalLb) - G_getH(normalLb) - 20
    for key, value in ipairs(normalChance) do
        local quality = key + 1
        if quality == 6 then
            quality = 7
        end
        local curQualityBg = G_addScale9Sp2(normalBg, ccp(px, py), string.format("crazytank_qualityn_%d.png", quality), CCRect(10, 10, 2, 2), CCSizeMake(120, 39), {anchorCcp = ccp(0, 1)})
        G_addLb(curQualityBg, getCenterPoint(curQualityBg), string.format("%.1f%%",  value* 100), G_getLS(22, 20), {anchorCcp = Anchor.MiddleCenter})
        

        px = px + G_getW(curQualityBg) + 10
        if key % 3 == 0 then
            py = py - G_getH(curQualityBg) - 10
            px = 40
        end
    end

    --高级刷新
    local highBg = G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer)  * 0.5 , G_getPy(normalBg) - G_getH(normalBg) - 20), "crazytank_dialog_kuang.png", CCRect(60, 60, 2, 2),
                            CCSizeMake(G_getW(self.bgLayer) - 40, 250), { anchorCcp = ccp(0.5, 1)})  
    local highLb = G_addLb(highBg, ccp(20, G_getH(highBg) - 20 ), getlocal("crazytank_mount_get_rs"), 
                                G_getLS(22,22),  {fColor = nil,anchorCcp = ccp(0, 1)})
    local px = 40
    local py = G_getPy(highLb) - G_getH(highLb) - 20
    for key, value in ipairs(highChance) do
        local quality = key + 1
        if quality == 6 then
            quality = 7
        end

        local curQualityBg = G_addScale9Sp2(highBg, ccp(px, py), string.format("crazytank_qualityn_%d.png", quality), CCRect(10, 10, 2, 2), CCSizeMake(120, 39), {anchorCcp = ccp(0, 1)})
        G_addLb(curQualityBg, getCenterPoint(curQualityBg), string.format("%.1f%%",  value* 100), G_getLS(22, 20), {anchorCcp = Anchor.MiddleCenter})
        
        px = px + G_getW(curQualityBg) + 10
        if key % 3 == 0 then
            py = py - G_getH(curQualityBg) - 10
            px = 40
        end
    end
    --一个提示
    G_addWrapLb2(highBg, ccp( G_getW(highBg) * 0.5, 50), getlocal("crazytank_mount_prop_tip"),  G_getLS(22, 20), G_getW(highBg) ,
            { lbType = "center", fColor = G_ColorYellowPro,  anchorCcp = ccp(0.5, 0.5) })
    
end


return crazytankMountProbDialog