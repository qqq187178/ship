-- 军旅兑换选择家具弹板
acJldhSelectSD = newSmallDialog:new()

function acJldhSelectSD:new(selectCallBack, selectFurnID)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectFurnID = selectFurnID
    nc.selectCallBack = selectCallBack

    return nc
end

function acJldhSelectSD:initContent()
    local combY = self.dialogHeight-110
    local combW = 174
    local combH = 40
    local combInterval = 30
    local combBeginX = (self.dialogWidth-combW*2-combInterval)/2
    self.sel1 = 0
    self.sel2 = 5 -- 目前只有橙色的能换
    self.sel3 = 0
    self.eachLineNum = 4

    local idTb = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1}
    self.list = dormitoryVoApi:getScreenedFurn(self.sel1,self.sel2,self.sel3,nil,true)

    local typeList,realList = dormitoryVoApi:getCanChooseTypeList(self.sel1)
    local cb1 = function(selectIdx)
        self.sel1 = selectIdx - 1
        if self.sel1 ~= 0 then
            self.sel1 = realList[self.sel1]
        end
        self.list = dormitoryVoApi:getScreenedFurn(self.sel1,self.sel2,self.sel3)
        self.tv:reloadData()
        self.noDataLb:setVisible(#self.list == 0)
    end
    G_createComboBoxBtn("",typeList,cb1,self.layerNum,1,idTb,combW,false,1,1,{pos={combBeginX,combY},parent=self.bgLayer,showProNum=2, picName={"newUI_comboxBtn21.png", "newUI_comboxBtn22.png", "newUI_comboxBtn22.png"},rowHeight=combH})

    -- local qualityList = dormitoryVoApi:getCanChooseQualityList()
    -- local cb2 = function(selectIdx)
    --     self.sel2 = selectIdx - 1
    --     self.list = dormitoryVoApi:getScreenedFurn(self.sel1,self.sel2,self.sel3)
    --     self.tv:reloadData()
    --     self.noDataLb:setVisible(#self.list == 0)
    -- end
    -- G_createComboBoxBtn("",qualityList,cb2,self.layerNum,1,idTb,combW,false,1,1,{pos={combBeginX + (combW+combInterval),combY},parent=self.bgLayer,showProNum=2, picName={"newUI_comboxBtn21.png", "newUI_comboxBtn22.png", "newUI_comboxBtn22.png"},rowHeight=combH})
    
    local styleList = dormitoryVoApi:getCanChooseStyleList()
    local cb3 = function(selectIdx)
        self.sel3 = selectIdx - 1
        self.list = dormitoryVoApi:getScreenedFurn(self.sel1,self.sel2,self.sel3,puted)
        self.tv:reloadData()
        self.noDataLb:setVisible(#self.list == 0)
    end
    G_createComboBoxBtn("",styleList,cb3,self.layerNum,1,idTb,combW,false,1,1,{pos={combBeginX + (combW+combInterval),combY},parent=self.bgLayer,showProNum=2, picName={"newUI_comboxBtn21.png", "newUI_comboxBtn22.png", "newUI_comboxBtn22.png"},rowHeight=combH})


    -- 家具列表
    local tvY = 105
    local tvH = combY - tvY - 30
    local callFunc = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callFun2 = function(isMoved)
        self.isMoved = isMoved
    end

    local getLen = function()
        return math.ceil(#self.list/self.eachLineNum)
    end
    
    self.tv = G_addTv(self.bgLayer,ccp(0, tvY),self.layerNum,CCSizeMake(self.dialogWidth, tvH),callFunc,callFun2,135,1,{anchorCcp=ccp(0,0),getLenFun=getLen,touchNum=4})
    local tvBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY-5), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-20, tvH+25), {anchorCcp=ccp(0.5, 0), childNum=0} )
    
    self.noDataLb = G_addLb(tvBg,getCenterPoint(tvBg),getlocal("dormitory_wgljj"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    self.noDataLb:setVisible(#self.list == 0)

    -- 确定按钮
    local function confirmFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.selectFurnID == nil then
            G_showTipsDialog(getlocal("task_tab3_fb_lab9"))
            do return end
        end

        -- local furnVo = dormitoryVoApi:getFurnVoById(self.selectFurnID)
        -- local exchangeList = acJldhVoApi:getCfg("exchangeList")
        -- if not(exchangeList[furnVo.FID]) then
        --     G_showTipsDialog(getlocal("ac_jldh_tipsInvalid"))
        --     do return end
        -- end 

        if self.selectCallBack then
            self.selectCallBack(self.selectFurnID)
        end
        self:close()
    end
    local btnConfirm = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2,50), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", confirmFun, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=6})

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=5})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=5})
end

function acJldhSelectSD:tvHandler(cell,idx,cellH)
    local iconW = 100
    local iconInterval = 30
    for i=1,self.eachLineNum,1 do
        local furn = self.list[idx*self.eachLineNum+i]
        if furn == nil then
            break
        end
        local cb = function()
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local height = 420
                local vo = dormitoryVoApi:getFurnVoById(furn.id)
                local cfg = dormitoryVoApi:getFurnCfgById(vo.FID)
                if cfg.quality == 6 then
                    height = 780
                end
                local source = 7
                -- if dormitoryVoApi:getFurnVoById(furn.id).isUsed == true then
                --     source = 5
                -- end
                dormitoryVoApi:showFurnDetail(self.layerNum+1,CCSizeMake(560,height),self,furn.id,source)
            end
        end
        local pic = dormitoryVoApi:getFurnWhenSelect(furn.id,cb)
        pic:setAnchorPoint(ccp(0.5,0.5))
        pic:setPosition(30+(iconW+iconInterval)*(i-1)+iconW/2, cellH-iconW/2)
        pic:setTouchPriority(-(self.layerNum-1)*20-3)
        cell:addChild(pic, 1)


        if dormitoryVoApi:getFurnVoById(furn.id).isUsed == true then
            -- local maskSp = G_addScale9Sp(cell, ccp(pic:getPositionX(), pic:getPositionY()-G_getW(pic)/2), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, 40), {anchorCcp=ccp(0.5, 0), childNum=2, opacity=180})
            -- G_addWrapLb(maskSp, getCenterPoint(maskSp), getlocal("dormitory_yfz"), G_getLS(18,14), maskSp:getContentSize().width - 5 , {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        else
            -- 选择框
            local function selectFunc(a, b, tag)
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                self.selectFurnID = furn.id

                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
            local touchSp = G_addSp(cell, ccp(pic:getPositionX()+G_getW(pic)/2, pic:getPositionY()-G_getW(pic)/2), "newUI_select2.png", {anchorCcp=ccp(1, 0), callFun=selectFunc, layerNum=self.layerNum, touchNum=3, childNum=2, scale=0.8})
            if self.selectFurnID == furn.id then -- 选中的
                G_addSp(touchSp, getCenterPoint(touchSp), "newUI_select1.png", {anchorCcp=ccp(0.5, 0.5)})
                touchSp:setOpacity(0)
            else
                touchSp:setOpacity(255)         
            end
        end
    end
end