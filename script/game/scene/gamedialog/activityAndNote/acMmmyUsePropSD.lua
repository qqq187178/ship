acMmmyUsePropSD=newSmallDialog:new()

function acMmmyUsePropSD:new(item, callBack, tipStr)
	local nc = {
    }
    setmetatable(nc, self)

    nc.item,nc.callBack,nc.tipStr = item, callBack, tipStr
	self.__index=self
	return nc
end

function acMmmyUsePropSD:initContent()
	local vo = acMmmyVoApi:getAcVo()
    local cfg = acMmmyVoApi:getAcCfg()

    self:initTableView(self.item)
end

function acMmmyUsePropSD:initTableView(item)
    local bkgSp=G_addSp_noPlist(self.bgLayer,"public/acMmmy/acMmmy_bkg3.jpg",ccp(self.dialogWidth*0.5, self.dialogHeight-68),{anchorCcp=ccp(0.5,1)})
    
    if item and item.type == "u" and item.key == "gems" then
        G_addSp(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+25), "resourse_icon_gem.png", {anchorCcp=ccp(0.5, 0.5), childNum=1,scale=2})
    else
        G_addItem(bkgSp, self.layerNum, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+15), 100, item, {anchorCcp=ccp(0.5,0.5), touchNum=5})
    end
    local nameLb=G_addLb(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5-42), item.name, G_getLS(20,16), {anchorCcp=ccp(0.5,1)})

    local tipStr=getlocal("warAirShip_getDialog_cost_tips", {item.num, item.name, self.drawNum})
    if self.tipStr then
        tipStr=self.tipStr
    end
    G_addWrapLb(self.bgLayer, ccp(10, 150), tipStr, G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0,0.5), lbType="center"})

    -- if self.isMark then
    --     local function callFun(p1,p2,idx)
    --         self.isSel = not self.isSel
    --         local img = self.isSel and "newUI_check_2.png" or "newUI_check_1.png"
    --         G_changeSprite(self.sp_sel,img)
    --     end
    --     local node = G_addNode(self.bgLayer, ccp(G_SW / 2, 110), {anchorCcp=ccp(0.5,0.5)})
    --     local sp_sel = G_addSp(node,ccp(0,0),"newUI_check_1.png",{layerNum = self.layerNum,callFun = callFun,anchorCcp = ccp(0,0.5)})
    --     local lb_sel = G_addLb(node,ccp(G_getPx(sp_sel) + G_getW(sp_sel,true) + 12,0),getlocal("ac_fshh_notice"),G_getLS(18,16),{fColor = ccc3(168,168,168),anchorCcp=ccp(0,0.5)})
    --     node:setContentSize(CCSizeMake(G_getW(sp_sel) + G_getW(lb_sel),1))
    --     node:setPositionX(G_getW(bkgSp)*0.5)
    --     self.sp_sel = sp_sel
    -- end

    local function hcFun()
        self:closeNew()
        if self.callBack then
            self.callBack()
        end
        -- if self.isMark then
        --     if self.isSel then
        --         G_setCache(self.markKey,"1")
        --     end
        -- end
    end
    local confirmBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth*0.5 - 50,30), getlocal("confirm"), "newUI_btn1.png", "newUI_btn1.png", hcFun, {touchNum=5, anchorCcp=ccp(1, 0)})

    local function cancelFun()
        if self.closeCallBack then
            self.closeCallBack()
        end
        self:closeNew()
    end
    local cancelBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth*0.5 + 50,30), getlocal("cancel"), "newUI_btn2.png", "newUI_btn2.png", cancelFun, {touchNum=5, anchorCcp=ccp(0, 0)})
end

function acMmmyUsePropSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
    G_rj("public/acMmmy/acMmmy_bkg3.jpg")
end
