acEtjtbOpenTzdDialog=newSmallDialog:new()

function acEtjtbOpenTzdDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 720
    self.taskData = nil;
    self.gridArr = {}
	return nc
end

function acEtjtbOpenTzdDialog:initContent()
    self.vo = acEtjtbVoApi:getAcVo()

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
    bkg:setAnchorPoint(ccp(0.5, 0.5))
    bkg:setPosition(ccp(self.dialogWidth / 2,self.dialogHeight - 418))
    bkg:setContentSize(CCSize(524, 365))
    self.bgLayer:addChild(bkg)

    local floor = G_addSp(self.bgLayer,ccp(4,self.dialogHeight - 100),"newUI_bkg8.png",{anchorCcp = ccp(0,0)})
    local title = G_addLb(floor, ccp(0,G_getH(floor) / 2),getlocal("ac_etjtb_open_tzd_pop_tips"),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    
    local str1 = getlocal("ac_etjtb_open_tzd_pop_info1")
    local str2 = getlocal("ac_etjtb_open_tzd_pop_info2")
    local str3 = getlocal("ac_etjtb_open_tzd_pop_info3")
    local tips1 = G_addWrapLb(self.bgLayer, ccp(65,self.dialogHeight - 140),str1,G_getLS(20,16),420,{anchorCcp=ccp(0,0.5),lbType = "left"})
    local y2 = G_getPy(tips1) - G_getH(tips1) / 2 - 15
    local tips2 = G_addWrapLb(self.bgLayer, ccp(65,y2),str2,G_getLS(20,16),420,{anchorCcp=ccp(0,0.5),lbType = "left"})
    local y3 = G_getPy(tips2) - G_getH(tips2) / 2 - 15
    local tips3 = G_addWrapLb(self.bgLayer, ccp(65,y3),str3,G_getLS(20,16),420,{anchorCcp=ccp(0,0.5),lbType = "left"})

    --使用探照灯
    local function chooseReward()
        if self.dataTb.okCallBack then
            self.dataTb.okCallBack()
        end
        self:close()
    end
    G_addBtn(self.bgLayer,self.layerNum + 1,ccp(self.dialogWidth / 2,55), getlocal("ac_etjtb_open_tzd_pop_btn"),"newUI_btn4.png","newUI_btn4.png",chooseReward,{anchorCcp = ccp(0.5,0.5)})
    self:createGrid()
end

function acEtjtbOpenTzdDialog:createGrid()
    -- local data = acEtjtbVoApi:getTzdCfgById(id)
    local row = 5
    local col = 5
    local mid = 2
    local width = 62
    local offsetX = 145
    local offsetY = 163
    for i =1,row do
        for j = 1,col do
            local x = (j - 1) * (width + mid) + offsetX
            local y = (i - 1) * (width + mid) + offsetY
            local sp = G_addSp(self.bgLayer,ccp(x,y),"ac_etjtb_btns_tzdsf.png",{anchorCcp = ccp(0.5,0.5)})
            local sp1 = G_addSp(self.bgLayer,ccp(x,y),"ac_etjtb_btns_tzds1.png",{anchorCcp = ccp(0.5,0.5)})
            local sp2 = G_addSp(self.bgLayer,ccp(x,y),"ac_etjtb_btns_tzds2.png",{anchorCcp = ccp(0.5,0.5)})
            sp1:setVisible(false)
            sp2:setVisible(false)
            if not self.gridArr[i] then
                self.gridArr[i] = {}
            end
            self.gridArr[i][j] = {sp = sp,spNo = sp1,spOk = sp2}
            if i == 3 and j == 3 then
                local role = G_addSp(self.bgLayer,ccp(x,y),"ac_etjtb_role.png",{scale = 0.45,anchorCcp = ccp(0.5,0.5)})
            end
            local o1 = 255 * 0.3
            local o2 = 255 * 0.7
            local o3 = 255 * 1
            local fade1 = CCFadeTo:create(0.5,o1)
            local fade2 = CCFadeTo:create(0.5,o2)
            local fade3 = CCFadeTo:create(0.5,o3)
            local carray2=CCArray:create()
            carray2:addObject(fade1)
            carray2:addObject(fade2)
            carray2:addObject(fade3)
            local seq = CCSequence:create(carray2)
            local repeatForever = CCRepeatForever:create(seq)
            sp2:runAction(repeatForever)
        end
    end
    self:refreshGrid()
end

function acEtjtbOpenTzdDialog:refreshGrid()
    local test = acEtjtbVoApi:getTzdCfgById(self.dataTb.tzdIdx)
    local mid = {3,3}
    for i = 1,#test do
        local point = test[i]
        local row = point[1] + mid[1]
        local col = point[2] + mid[2]
        local node = self.gridArr[row][col]
        local s_row =  point[1] + self.vo.curp[1]
        local s_col =  point[2] + self.vo.curp[2]
        local gridData = acEtjtbVoApi:getCurGridData(s_row,s_col)
        if gridData then
            if gridData[2] == 0 then            --未走过 可以点亮
                node.spOk:setVisible(true)
            elseif gridData[2] == 1 then        --已经走过 不能点亮
                node.spNo:setVisible(true)
            end
        else                                    --周围没有该格子 隐藏
            -- node.sp:setVisible(false)
        end
    end
end

function acEtjtbOpenTzdDialog:dispose()

end




