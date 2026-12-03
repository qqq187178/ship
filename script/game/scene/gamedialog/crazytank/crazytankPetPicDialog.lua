local crazytankPetPicDialog = class("crazytankPetPicDialog", smallDialog:new())

function crazytankPetPicDialog:ctor(layerNum)
    self.layerNum = layerNum

    self.vo = crazytankVoApi:getVo()
    self.cfg = crazytankVoApi:getCfg()
    self.petcfg = crazytankVoApi:getPetCfg()

    crazytankVoApi:addShowedDialog(self)
end

function crazytankPetPicDialog:dispose()

    crazytankVoApi:removeShowedDialog(self)
end

function crazytankPetPicDialog:showPetPicDialog(layerNum)
    crazytankPetPicDialog:create():initPetPicDialog(layerNum)
end

function crazytankPetPicDialog:initPetPicDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = false

    local sd_w, sd_h = 546, 860

    self.bgSize = CCSizeMake(sd_w, sd_h)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local bgSprite,closeBtn,closeBtnMenu =  G_CreateCrazytank_SmallDialog1(self.bgSize, {getlocal("crazytank_pet_handbook")},function ()
        self:close()
    end, self.layerNum, {addBlackBg = true})
    self.bgLayer = bgSprite
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0, layerNum = self.layerNum, touchNum = 3, anchorCcp = ccp(0.5, 0),callFun=handler(self, self.close)})

	G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0,layerNum = self.layerNum, touchNum = 3, anchorCcp = ccp(0.5, 1),callFun=handler(self, self.close)})

    sceneGame:addChild(self.dialogLayer, self.layerNum)

    local curBo = crazytankVoApi:getActiveVo().pet and crazytankVoApi:getActiveVo().pet.bo or {}
    local tvWidth,tvHeight,cellHeight = 520,780, 220
    local bookList,bookListNum,cellHeightTb = crazytankVoApi:formatPetListToShow( )
    local celltitleH = 38

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("rankKuang.png",CCRect(15,15,2,2),function() end)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setOpacity(0)
    tvBg:setContentSize(CCSizeMake(tvWidth,tvHeight))
    tvBg:setPosition(ccp(sd_w*0.5,25))
    self.bgLayer:addChild(tvBg) 

    -- local strSize2 = G_isAsia() and 20 or 18
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return bookListNum--SizeOfTable()
        elseif fn=="tableCellSizeForIndex" then
            local useCellHeight = cellHeightTb[bookListNum - idx] > 1 and ( ( cellHeight - celltitleH ) * cellHeightTb[bookListNum - idx] + celltitleH ) or cellHeight

            return  CCSizeMake(tvWidth, useCellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local realTujianH = cellHeight - celltitleH
            local useCellHeight = cellHeightTb[bookListNum - idx] > 1 and ( realTujianH * cellHeightTb[bookListNum - idx] + celltitleH ) or cellHeight
            --cell内 高度 245
            local cellBg = G_addScale9Sp2(cell,ccp(0,useCellHeight),"crazytank_newUIBg1.png",CCRect(15,15,2,2),CCSizeMake(tvWidth, useCellHeight - 3),{anchorCcp=ccp(0,1)})
            local titleBg = G_addSp3(cell, ccp(tvWidth * 0.5,useCellHeight), "crazytank_newtitlebg.png", {anchorCcp = ccp(0.5, 1),noTouch = true})
            local qualityIdx = bookListNum - idx
            local titleSp = G_addSp3(titleBg,getCenterPoint(titleBg),"crazypet_zimu_quality"..qualityIdx..".png",{anchorCcp=ccp(0.5,0.5)})

            local tujianTb = bookList[qualityIdx]



            for k,v in pairs(tujianTb) do
                local xIdx = k % 4 == 0 and 4 or k % 4
                tjPosx = xIdx * 124 + 13
                tjPosy = useCellHeight - math.ceil(k / 4) * realTujianH - 38 + ( k > 4 and 8 or 0)
                
                local ptb = {pos=ccp(tjPosx,tjPosy),anchorCcp=ccp(1,0)}
                crazytankVoApi:getTujianPic(cellBg,self.layerNum,function()
                    self:reloadTv()
                end,v,ptb)
            end

            return cell
        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth, tvHeight),nil)
    tableView:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tableView:setPosition(ccp(0,0))
    tvBg:addChild(tableView,2)
    tableView:setMaxDisToBottomOrTop(100)
    self.tv = tableView
end

function crazytankPetPicDialog:reloadTv( )
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint) 
    end
end

return crazytankPetPicDialog