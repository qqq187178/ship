acJdgfreStartSD=newSmallDialog:new()

function acJdgfreStartSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 536
    nc.dialogHeight = 405
	return nc
end

function acJdgfreStartSD:initOtherParams(params)
    self.mapIndex = params.mapIndex
    self.parentDialog = params.parentDialog
end

function acJdgfreStartSD:initContent()
    self.vo = acJdgfVoApi:getAcVo()
    local contentbg = G_addSp(self.bgLayer,ccp(self.dialogWidth / 2,self.dialogHeight - 73),"ac_jdgf_restart_centern.png",{anchorCcp = ccp(0.5,1)})
    local tips1 = G_addWrapLb(contentbg,getCenterPoint(contentbg),getlocal("ac_jdgf_restart_tips"),G_getLS(20,18),500, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})


    local function nextLevelFunc()
        self:onRestart()
    end
    self.nextBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth / 2 - 27.5,56), getlocal("confirm"), 
                             "newUI_btn5.png", "newUI_btn5.png", nextLevelFunc, {anchorCcp=ccp(1,0)})
    
    -- 退出按钮  
    local function exitFunc()
        self:close()
    end
    self.exitBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth / 2 + 27.5, 56), getlocal("cancel"), 
                             "newUI_btn4.png", "newUI_btn4.png", exitFunc, {anchorCcp=ccp(0,0)})


    local se_node_gem = G_addNode(self.nextBtn, ccp(0, G_getH(self.nextBtn) + 18), {
        anchorCcp = ccp(0.5, 0.5),
    })
    self.ctLb = G_addLb(se_node_gem, ccp(0,0), getlocal("super_weapon_challenge_num").. acJdgfVoApi:getChangeTicketNum(),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})

    local addClick = function()
        acJdgfVoApi:buyItem(self.layerNum,function()
            self:refreshUI()
        end)
    end
    local ct_add = G_addSp(se_node_gem,ccp(G_getPx(self.ctLb)+G_getW(self.ctLb)+5,0),"newUI_plusBtn.png",{scale=0.7,layerNum = self.layerNum,callFun = addClick,anchorCcp = ccp(0,0.5),tag = 2})
    local mW = G_getW(self.ctLb, true) + G_getW(ct_add,true) + 5
    se_node_gem:setContentSize(CCSizeMake(mW, 1))
    se_node_gem:setPositionX(G_getW(self.nextBtn) * 0.5)
    se_node_gem:setAnchorPoint(ccp(0.5, 0.5))
end

function acJdgfreStartSD:onRestart()
    -- 请求重新开始当前关卡
    if acJdgfVoApi:getChangeTicketNum() <= 0 then
        G_showTipsDialog(getlocal("backstage30055"))
        return
    end
    acJdgfVoApi:requestEnterLevel(self.mapIndex, function()
         -- 如果有父对话框，通知它重新开始
        if self.parentDialog and self.parentDialog.restartGame then
            self.parentDialog:restartGame()
        end
        -- 关闭结果界面
        self:close()
    end)
end


function acJdgfreStartSD:refreshUI()
    self.ctLb:setString(getlocal("super_weapon_challenge_num").. acJdgfVoApi:getChangeTicketNum())
    self.nextBtn:setEnabled(acJdgfVoApi:getChangeTicketNum() > 0)
end

function acJdgfreStartSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end



