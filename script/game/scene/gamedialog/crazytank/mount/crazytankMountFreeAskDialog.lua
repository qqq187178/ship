--[[
    询问是否放生
]]

local crazytankMountFreeAskDialog = class("crazytankMountFreeAskDialog", smallDialog:new())


function crazytankMountFreeAskDialog:dispose()
    crazytankVoApi:removeShowedDialog(self)
    self = nil
end

function crazytankMountFreeAskDialog:ctor(layerNum, info, callback)
    self.layerNum = layerNum
    crazytankVoApi:addShowedDialog(self)

    self.isTouch= true
    local size = CCSizeMake(500, 400)
    local dialogBg, closeBtn, closeMenu = G_CreateCrazytank_SmallDialog2(size, handler(self, self.close), self.layerNum,{addBlackBg = true} )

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
    G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) - 50 ), getlocal("crazytank_mount_free_title"), 
        G_getLS(30,25),  {fColor = nil,anchorCcp = ccp(0.5, 0.5)})


    --背景框
    local bg = G_addScale9Sp2(self.bgLayer, ccp(size.width * 0.5, size.height - 90 ) , "crazytank_dialog_kuang.png", CCRect(60, 60, 2, 2),
                        CCSizeMake( size.width - 70, 200  ), { anchorCcp = ccp(0.5, 1)})

    local lvStr = "Lv." .. info.lv
    local nameStr = crazytankVoApi:getMountNameStr(info.id)
    local desStr1 = getlocal("crazytank_mount_free_tip") .. lvStr .. nameStr
    G_addWrapLb2(bg, ccp(G_getW(bg) * 0.5, G_getH(bg) * 0.5 + 20 ), desStr1,  G_getLS(22, 20), G_getW(bg) ,{ lbType = "center", anchorCcp = ccp(0.5, 0) })
        
    --返还数量
    local backLb  = G_addLb(bg, ccp(G_getW(bg) * 0.5 - 2, G_getH(bg) * 0.5 - 20 ), getlocal("crazytank_mount_free_back"), 
                            G_getLS(22, 20),  {fColor = nil,anchorCcp = ccp(1, 0.5)})
    local pic = "crazytank_" .. info.key .. ".png"
    local icon = G_addSp3(bg, ccp( G_getPx(backLb) + 5 ,  G_getPy(backLb) ), pic, { scale = 0.45, anchorCcp = ccp(0, 0.5)})
        
    G_addLb(bg, ccp(G_getPx(icon) + G_getW(icon, true) + 5 ,  G_getPy(icon)), info.num , 
                            G_getLS(22, 20),  {fColor = nil,anchorCcp = ccp(0, 0.5)})

    local btnPy = 60
    --取消
    local function onClickCancel()
        self:close()
    end
    local btn1 = G_createBotton(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.25 , btnPy ), nil, "crazytank_mount_get1.png", "crazytank_mount_get_down1.png", "crazytank_mount_get1.png", onClickCancel, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))     
    G_addLb(btn1, ccp(G_getW(btn1) * 0.5, G_getH(btn1) * 0.5 ), getlocal("cancel"), 
            G_getLS(22,22),  {fColor = ccc3(0,0,0), anchorCcp = ccp(0.5, 0.5)})
    
    --确定
    local function onClickSure()
        if callback then
            callback()
        end
        self:close()
    end
    local btn2 = G_createBotton(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.75 , btnPy ), nil, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", onClickSure, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))     
    G_addLb(btn2, ccp(G_getW(btn2) * 0.5, G_getH(btn2) * 0.5 ), getlocal("activity_huoxianmingjiang_queren"), 
            G_getLS(22,22),  {fColor = ccc3(0,0,0), anchorCcp = ccp(0.5, 0.5)})
    

end




return crazytankMountFreeAskDialog