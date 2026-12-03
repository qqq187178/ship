acTzjhUsePropSD=newSmallDialog:new()

function acTzjhUsePropSD:new(item, callBack, tipStr)
	local nc = {
    }
    setmetatable(nc, self)

    nc.item,nc.callBack,nc.tipStr = item, callBack, tipStr
	self.__index=self
	return nc
end

function acTzjhUsePropSD:initOtherParams(params)
    if params.markKey then
        self.markKey = params.markKey
    end
end

function acTzjhUsePropSD:initContent()
    self:initTableView(self.item)
end

function acTzjhUsePropSD:initTableView(item)
    local bkgSp=G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5, 1), childNum=1})

    local tipsBg = G_addScale9Sp(bkgSp, ccp(G_getW(bkgSp)/2, G_getH(bkgSp)-20), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-10, 160), {anchorCcp=ccp(0.5, 1)})
    local tipStr=getlocal("warAirShip_getDialog_cost_tips", {item.num, item.name, self.drawNum})
    if self.tipStr then
        tipStr=self.tipStr
    end
    G_addWrapLb(tipsBg, getCenterPoint(tipsBg), tipStr, G_getLS(20,16), G_getW(tipsBg)-20, {anchorCcp=ccp(0.5,0.5), lbType="center"})

    -- if self.markKey then
    --     local function callFun(p1,p2,idx)
    --         self.isSel = not self.isSel
    --         local img = self.isSel and "newUI_check_2.png" or "newUI_check_1.png"
    --         G_changeSprite(self.sp_sel,img)
    --     end
    --     local node = CCNode:create()
    --     node:setAnchorPoint(ccp(0.5, 0.5))
    --     node:setPosition(ccp(self.dialogWidth/2, 165))
    --     self.bgLayer:addChild(node, 3)

    --     local sp_sel = G_addSp(node,ccp(0,0),"newUI_check_1.png",{layerNum = self.layerNum,callFun = callFun,anchorCcp = ccp(0,0.5)})
    --     local lb_sel = G_addLb(node,ccp(G_getPx(sp_sel) + G_getW(sp_sel,true) + 12,0),getlocal("alienWeapon_not_prompt_day"),G_getLS(18,16),{fColor = ccc3(255,255,255),anchorCcp=ccp(0,0.5)})
    --     node:setContentSize(CCSizeMake(G_getW(sp_sel) + G_getW(lb_sel),1))
    --     node:setPositionX(G_getW(bkgSp)*0.5)
    --     self.sp_sel = sp_sel
    -- end

    local btnY = 75
    local function hcFun()
        self:closeNew()
        if self.callBack then
            self.callBack()
        end
        -- if self.markKey then
        --     if self.isSel then
        --         local zoneId=base.curZoneID
        --         local uid=playerVoApi:getUid()
        --         local key=zoneId.."@"..uid.."@dailyPrompt".."@"..self.markKey
        --         local valueStr=base.serverTime
        --         CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
        --         CCUserDefault:sharedUserDefault():flush()
        --     end
        -- end
    end
    local confirmBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth*0.5 - 50, btnY), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", hcFun, {touchNum=5, anchorCcp=ccp(1, 0.5)})
    if item and item.type == "u" and item.key == "gems" then
        G_addSp(confirmBtn, ccp(G_getW(confirmBtn)*0.5, G_getH(confirmBtn)+20), "IconGold.png", {anchorCcp=ccp(1, 0.5), childNum=1})
    else
        G_addItem(confirmBtn, self.layerNum, ccp(G_getW(confirmBtn)*0.5, G_getH(confirmBtn)+20), 40, item, {anchorCcp=ccp(1, 0.5), touchNum=5})
    end
    G_addLb(confirmBtn, ccp(G_getW(confirmBtn)*0.5 + 5, G_getH(confirmBtn)+20), item.num, G_getLS(18,16),{anchorCcp=ccp(0,0.5)})


    local function cancelFun()
        if self.closeCallBack then
            self.closeCallBack()
        end
        self:closeNew()
    end
    local cancelBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth*0.5 + 50, btnY), getlocal("cancel"), "newUI_btn4.png", "newUI_btn4.png", cancelFun, {touchNum=5, anchorCcp=ccp(0, 0.5)})
end

function acTzjhUsePropSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
    G_rj("public/acMmmy/acMmmy_bkg3.jpg")
end
